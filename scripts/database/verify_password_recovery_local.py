#!/usr/bin/env python3
"""End-to-end recovery test for a disposable loopback Supabase stack only.

The Edge Function must run with RECOVERY_SMS_TEST_MODE=true and a matching
RECOVERY_SMS_TEST_CODE. Never point this script at a hosted project.
"""
import argparse
import base64
import json
import secrets
import urllib.error
import urllib.parse
import urllib.request


class HttpFailure(Exception):
    def __init__(self, status, body):
        super().__init__(f'HTTP {status}')
        self.status = status
        self.body = body


def call(url, key, method, payload):
    request = urllib.request.Request(
        url,
        data=json.dumps(payload).encode() if payload is not None else None,
        headers={
            'content-type': 'application/json',
            'apikey': key,
            'authorization': f'Bearer {key}',
        },
        method=method,
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            raw = response.read()
            return response.status, json.loads(raw) if raw else None
    except urllib.error.HTTPError as error:
        raw = error.read()
        try:
            body = json.loads(raw)
        except ValueError:
            body = {}
        raise HttpFailure(error.code, body) from None


def expect_failure(url, key, payload, expected):
    try:
        call(url, key, 'POST', payload)
    except HttpFailure as error:
        assert error.status == expected, (error.status, expected)
    else:
        raise AssertionError(f'expected HTTP {expected}')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--status-json', required=True)
    parser.add_argument('--base-url', required=True)
    parser.add_argument('--test-code', required=True)
    parser.add_argument('--expect-sms-failure', action='store_true')
    args = parser.parse_args()
    parsed = urllib.parse.urlparse(args.base_url)
    if parsed.scheme != 'http' or parsed.hostname not in ('127.0.0.1', 'localhost'):
        raise SystemExit('Only disposable loopback Supabase stacks are allowed')
    assert len(args.test_code) == 6 and args.test_code.isdigit()
    with open(args.status_json, encoding='utf-8') as status_file:
        keys = json.load(status_file)
    service = keys['SERVICE_ROLE_KEY']
    anon = keys['ANON_KEY']
    base = args.base_url.rstrip('/')
    admin = f'{base}/auth/v1/admin/users'
    function = f'{base}/functions/v1/password-recovery'
    suffix = secrets.token_hex(5)
    email = f'recovery-e2e-{suffix}@horus.edu.eg'
    other_email = f'recovery-other-{suffix}@horus.edu.eg'
    old_password = 'OriginalPass123!'
    new_password = 'ReplacementPass123!'
    phone = '+201' + str(secrets.randbelow(900000000) + 100000000)
    second_phone = '+202' + str(secrets.randbelow(900000000) + 100000000)
    image = base64.b64encode(base64.b64decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScL8WQAAAABJRU5ErkJggg=='
    )).decode()
    created = []
    try:
        for account_email, account_phone in ((email, phone), (other_email, second_phone)):
            _, user = call(admin, service, 'POST', {
                'email': account_email, 'password': old_password,
                'phone': account_phone, 'email_confirm': True, 'phone_confirm': True,
            })
            assert user.get('phone_confirmed_at')
            assert str(user.get('phone', '')).lstrip('+') == account_phone.lstrip('+')
            created.append(user['id'])
        for user_id, student_id in zip(created, ('REC-E2E-1', 'REC-E2E-2')):
            call(f'{base}/rest/v1/profiles?id=eq.{user_id}', service, 'PATCH',
                 {'student_id': student_id})
            _, profile = call(f'{base}/rest/v1/profiles?id=eq.{user_id}&select=email,student_id,is_active,is_banned', service, 'GET', None)
            assert profile and profile[0]['student_id'] == student_id
            assert profile[0]['is_active'] and not profile[0]['is_banned']
        _, old_session = call(f'{base}/auth/v1/token?grant_type=password', anon, 'POST',
                              {'email': email, 'password': old_password})
        old_refresh = old_session['refresh_token']
        _, ticket = call(function, anon, 'POST', {
            'action': 'start', 'email': email, 'phone': phone, 'studentId': 'REC-E2E-1',
        })
        bad = {'id': ticket['id'], 'ticket': ticket['ticket']}
        expect_failure(function, anon, {'action': 'reset', **bad,
                       'resetTicket': '0' * 64, 'password': new_password}, 403)
        expect_failure(function, anon, {'action': 'upload', **bad,
                       'mime': 'image/png', 'image': 'invalid'}, 400)
        _, response = call(function, anon, 'POST', {'action': 'upload', **bad,
                                                   'mime': 'image/png', 'image': image})
        assert response['status'] == 'pending'
        _, unmatched = call(function, anon, 'POST', {
            'action': 'start', 'email': f'unknown-{suffix}@horus.edu.eg',
            'phone': phone, 'studentId': 'REC-E2E-1',
        })
        _, unmatched_response = call(function, anon, 'POST', {
            'action': 'upload', 'id': unmatched['id'], 'ticket': unmatched['ticket'],
            'mime': 'image/png', 'image': image,
        })
        assert unmatched_response == response
        expect_failure(function, anon, {
            'action': 'verify', 'id': unmatched['id'],
            'ticket': unmatched['ticket'], 'code': args.test_code,
        }, 400)
        if args.expect_sms_failure:
            expect_failure(function, anon, {'action': 'verify', **bad,
                           'code': args.test_code}, 400)
            print('PASS: failed SMS and unmatched identities have identical public responses; no OTP is usable')
            return
        expect_failure(function, anon, {'action': 'verify', **bad, 'code': '000000'}, 400)
        _, verified = call(function, anon, 'POST', {'action': 'verify', **bad,
                                                  'code': args.test_code})
        expect_failure(function, anon, {'action': 'verify', **bad,
                       'code': args.test_code}, 400)
        _, complete = call(function, anon, 'POST', {'action': 'reset', **bad,
                          'resetTicket': verified['resetTicket'], 'password': new_password})
        assert complete['status'] == 'complete'
        expect_failure(function, anon, {'action': 'reset', **bad,
                       'resetTicket': verified['resetTicket'], 'password': new_password}, 403)
        expect_failure(f'{base}/auth/v1/token?grant_type=password', anon,
                       {'email': email, 'password': old_password}, 400)
        _, new_session = call(f'{base}/auth/v1/token?grant_type=password', anon, 'POST',
                              {'email': email, 'password': new_password})
        assert 'access_token' in new_session
        try:
            call(f'{base}/auth/v1/token?grant_type=refresh_token', anon, 'POST',
                 {'refresh_token': old_refresh})
        except HttpFailure as error:
            old_refresh_state = f'rejected ({error.status})'
        else:
            old_refresh_state = 'still accepted'
        _, cross = call(function, anon, 'POST', {
            'action': 'start', 'email': other_email, 'phone': phone,
            'studentId': 'REC-E2E-2',
        })
        _, cross_pending = call(function, anon, 'POST', {
            'action': 'upload', 'id': cross['id'], 'ticket': cross['ticket'],
            'mime': 'image/png', 'image': image,
        })
        assert cross_pending['status'] == 'pending'
        expect_failure(function, anon, {'action': 'verify', 'id': cross['id'],
                       'ticket': cross['ticket'], 'code': args.test_code}, 400)
        assert old_refresh_state != 'still accepted', 'old session refresh remained valid'
        for _ in range(4):
            call(function, anon, 'POST', {
                'action': 'start', 'email': email, 'phone': phone,
                'studentId': 'REC-E2E-1',
            })
        expect_failure(function, anon, {
            'action': 'start', 'email': email, 'phone': phone,
            'studentId': 'REC-E2E-1',
        }, 429)
        print('PASS: recovery, new-password login, old-session revocation, replay and cross-account denial')
    finally:
        for user_id in created:
            try:
                call(f'{admin}/{user_id}', service, 'DELETE', None)
            except HttpFailure:
                print('WARNING: disposable test user cleanup failed')


if __name__ == '__main__':
    main()
