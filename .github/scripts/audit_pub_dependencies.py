#!/usr/bin/env python3
"""Audit resolved public Pub versions with OSV; send no source, tokens or root name."""
import json
from pathlib import Path
import re
import sys
import urllib.request

graph = json.loads(Path(sys.argv[1]).read_text())
packages = [item for item in graph['packages'] if item['source'] == 'hosted']
if not packages:
    raise SystemExit('No hosted dependency inventory was resolved; refusing an empty audit.')
queries = []
for item in packages:
    if not re.fullmatch(r'[a-zA-Z0-9_]+', item['name']) or not isinstance(item['version'], str):
        raise SystemExit('Invalid public dependency inventory.')
    queries.append({'package': {'ecosystem': 'Pub', 'name': item['name']}, 'version': item['version']})
findings = set()
for start in range(0, len(queries), 100):
    pending = queries[start:start+100]
    for page in range(10):
        request = urllib.request.Request('https://api.osv.dev/v1/querybatch',
            data=json.dumps({'queries': pending}).encode(),
            headers={'Content-Type': 'application/json'}, method='POST')
        with urllib.request.urlopen(request, timeout=45) as response:
            result = json.loads(response.read(4 * 1024 * 1024))
        rows = result.get('results')
        if not isinstance(rows, list) or len(rows) != len(pending):
            raise SystemExit('OSV returned an incomplete dependency audit.')
        continuation = []
        for query, row in zip(pending, rows, strict=True):
            for vulnerability in row.get('vulns', []):
                findings.add((query['package']['name'], query['version'], vulnerability['id']))
            if row.get('next_page_token'):
                continuation.append({**query, 'page_token': row['next_page_token']})
        pending = continuation
        if not pending:
            break
    if pending:
        raise SystemExit('OSV pagination limit reached; audit was not complete.')
for name, version, identifier in sorted(findings):
    print(f'Advisory: {name}@{version}: {identifier}')
if findings:
    raise SystemExit('Version-specific Pub advisories require review before delivery.')
print(f'OSV: {len(packages)} resolved hosted Pub dependencies checked; no known advisories returned. This is not proof that unknown vulnerabilities are absent.')
