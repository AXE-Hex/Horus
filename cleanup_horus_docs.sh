#!/usr/bin/env bash
set -Eeuo pipefail

# ============================================================
# HORUS DOCS CLEANUP
# ============================================================
# ينفذ:
# 1. إنشاء branch مستقل للتنظيف.
# 2. حذف ملفات مراحل Codex القديمة 01-05 و08.
# 3. نقل 06 و07 إلى docs/plans بأسماء أوضح.
# 4. نقل تقرير Full Redesign القديم إلى docs/archive.
# 5. إصلاح الروابط داخل التقرير المؤرشف.
# 6. إصلاح معلومات Supabase seed القديمة داخل CI_CD.md.
# 7. فحص عدم وجود references مكسورة للملفات المحذوفة.
# 8. تشغيل git diff --check.
#
# لا يقوم بعمل commit أو push تلقائيًا.
# ============================================================

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"

if [[ -z "$ROOT" ]]; then
  echo "ERROR: شغّل السكربت من داخل Git repository."
  exit 1
fi

cd "$ROOT"

REPO_NAME="$(basename "$ROOT")"

if [[ "$REPO_NAME" != "Horus" ]]; then
  echo "WARNING: اسم المستودع الحالي هو: $REPO_NAME"
  echo "المتوقع: Horus"
  read -r -p "هل تريد الاستمرار؟ [y/N] " answer
  [[ "${answer,,}" == "y" ]] || exit 1
fi

echo "==> Repository: $ROOT"

# ------------------------------------------------------------
# 1. حماية التعديلات المحلية
# ------------------------------------------------------------

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo
  echo "ERROR: توجد تعديلات tracked غير محفوظة في Git."
  echo "احفظها بـ commit أو stash أولًا حتى لا تختلط مع تنظيف docs."
  git status --short
  exit 1
fi

if [[ -n "$(git ls-files --others --exclude-standard)" ]]; then
  echo
  echo "WARNING: توجد ملفات untracked:"
  git ls-files --others --exclude-standard
  echo
  read -r -p "الاستمرار بدون لمس هذه الملفات؟ [y/N] " answer
  [[ "${answer,,}" == "y" ]] || exit 1
fi

# ------------------------------------------------------------
# 2. إنشاء branch مستقل
# ------------------------------------------------------------

CURRENT_BRANCH="$(git branch --show-current)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BRANCH="docs-cleanup-$STAMP"

echo
echo "==> Current branch: $CURRENT_BRANCH"
echo "==> Creating branch: $BRANCH"

git switch -c "$BRANCH"

# ------------------------------------------------------------
# 3. التأكد من وجود docs
# ------------------------------------------------------------

if [[ ! -d docs ]]; then
  echo "ERROR: docs/ غير موجود."
  exit 1
fi

mkdir -p docs/plans
mkdir -p docs/archive

# ------------------------------------------------------------
# 4. حذف ملفات المراحل القديمة التي انتهى دورها
# ------------------------------------------------------------

DELETE_FILES=(
  "docs/01_LARGE_FILE_DECOMPOSITION.md"
  "docs/02_DATABASE_CONTRACT_REPAIR.md"
  "docs/03_RBAC_PROFILE_SECURITY.md"
  "docs/04_RLS_DATABASE_AUTHORIZATION.md"
  "docs/05_STORAGE_EDGE_FUNCTIONS.md"
  "docs/08_PRODUCTION_CI_CD.md"
)

echo
echo "==> Removing obsolete remediation prompts..."

for file in "${DELETE_FILES[@]}"; do
  if [[ -e "$file" ]]; then
    git rm "$file"
    echo "REMOVED: $file"
  else
    echo "SKIP: $file not found"
  fi
done

# ------------------------------------------------------------
# 5. نقل الخطط التي ما زالت مطلوبة
# ------------------------------------------------------------

echo
echo "==> Moving active unfinished plans..."

if [[ -e "docs/06_TYPED_DATA_LAYER.md" ]]; then
  git mv \
    "docs/06_TYPED_DATA_LAYER.md" \
    "docs/plans/TYPED_DATA_LAYER.md"
fi

if [[ -e "docs/07_TESTING_FOUNDATION.md" ]]; then
  git mv \
    "docs/07_TESTING_FOUNDATION.md" \
    "docs/plans/TESTING_FOUNDATION.md"
fi

# ------------------------------------------------------------
# 6. أرشفة تقرير الـ redesign القديم
# ------------------------------------------------------------

ARCHIVE_FILE="docs/archive/FULL_REDESIGN_SECURITY_DATA_AUDIT_2026-10-01.md"

echo
echo "==> Archiving historical redesign audit..."

if [[ -e "docs/FULL_REDESIGN_SECURITY_DATA_AUDIT.md" ]]; then
  git mv \
    "docs/FULL_REDESIGN_SECURITY_DATA_AUDIT.md" \
    "$ARCHIVE_FILE"
fi

# ------------------------------------------------------------
# 7. إصلاح relative links داخل الملف المؤرشف
# ------------------------------------------------------------

if [[ -f "$ARCHIVE_FILE" ]]; then
python3 <<'PY'
from pathlib import Path
import re

path = Path("docs/archive/FULL_REDESIGN_SECURITY_DATA_AUDIT_2026-10-01.md")
text = path.read_text(encoding="utf-8")

# الملف كان موجودًا مباشرة داخل docs/.
# بعد نقله إلى docs/archive/ يجب أن تصبح روابط ملفات docs الأخرى ../FILE.md

def fix_link(match):
    label = match.group(1)
    target = match.group(2)

    if (
        target.startswith(("http://", "https://", "../", "./", "/", "#"))
        or "://" in target
    ):
        return match.group(0)

    # عدّل فقط روابط Markdown إلى ملفات .md محلية
    if target.lower().endswith(".md"):
        return f"[{label}](../{target})"

    return match.group(0)

text = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", fix_link, text)

path.write_text(text, encoding="utf-8")
PY
fi

# ------------------------------------------------------------
# 8. تحديث CI_CD.md — إصلاح معلومات seed القديمة
# ------------------------------------------------------------

CI_DOC="docs/CI_CD.md"

if [[ -f "$CI_DOC" ]]; then
  echo
  echo "==> Updating stale Supabase seed documentation..."

python3 <<'PY'
from pathlib import Path
import re

path = Path("docs/CI_CD.md")
text = path.read_text(encoding="utf-8")

old_patterns = [
    r"`supabase/config\.toml` disables seed execution because the schema is created entirely by migrations and the repository has no seed data file\.",
    r"supabase/config\.toml disables seed execution because the schema is created entirely by migrations and the repository has no seed data file\.",
]

replacement = (
    "`supabase/seed.sql` is enabled for the local Supabase development environment "
    "and is applied by `supabase db reset` after migrations. The seed contains "
    "development-only accounts and synthetic fixture data and must not be treated "
    "as production data or deployed automatically to staging/production."
)

changed = False

for pattern in old_patterns:
    new_text, count = re.subn(pattern, replacement, text, flags=re.IGNORECASE)
    if count:
        text = new_text
        changed = True

# Fallback for small wording variations around the known stale statement.
if not changed:
    lines = text.splitlines()
    output = []
    replaced = False

    for line in lines:
        lower = line.lower()

        if (
            "supabase/config.toml" in lower
            and "seed" in lower
            and (
                "disable" in lower
                or "no seed" in lower
                or "no seed data" in lower
            )
        ):
            output.append(replacement)
            replaced = True
        else:
            output.append(line)

    if replaced:
        text = "\n".join(output) + ("\n" if text.endswith("\n") else "")
        changed = True

if not changed:
    print(
        "WARNING: لم أجد النص القديم الخاص بالـ seed داخل CI_CD.md. "
        "راجع الملف يدويًا."
    )
else:
    path.write_text(text, encoding="utf-8")
    print("UPDATED: docs/CI_CD.md")
PY
fi

# ------------------------------------------------------------
# 9. البحث عن references قديمة للملفات المحذوفة/المنقولة
# ------------------------------------------------------------

echo
echo "==> Checking old documentation references..."

OLD_NAMES=(
  "01_LARGE_FILE_DECOMPOSITION.md"
  "02_DATABASE_CONTRACT_REPAIR.md"
  "03_RBAC_PROFILE_SECURITY.md"
  "04_RLS_DATABASE_AUTHORIZATION.md"
  "05_STORAGE_EDGE_FUNCTIONS.md"
  "06_TYPED_DATA_LAYER.md"
  "07_TESTING_FOUNDATION.md"
  "08_PRODUCTION_CI_CD.md"
  "FULL_REDESIGN_SECURITY_DATA_AUDIT.md"
)

FOUND_OLD_REFS=0

for name in "${OLD_NAMES[@]}"; do
  if git grep -n -F "$name" -- . ':!docs/archive/*' >/tmp/horus-doc-ref.txt 2>/dev/null; then
    echo
    echo "WARNING: reference إلى $name:"
    cat /tmp/horus-doc-ref.txt
    FOUND_OLD_REFS=1
  fi
done

rm -f /tmp/horus-doc-ref.txt

# ------------------------------------------------------------
# 10. التحقق من الملفات الأساسية التي يجب ألا تُحذف
# ------------------------------------------------------------

KEEP_FILES=(
  "docs/DESIGN_SYSTEM.md"
  "docs/DESIGN_SYSTEM_IMPLEMENTATION.md"
  "docs/SCREEN_INVENTORY.md"
  "docs/DATABASE_CONTRACT.md"
  "docs/DATABASE_SECURITY_AUDIT.md"
  "docs/DATABASE_VALIDATION.md"
  "docs/DATABASE_INVENTORY.md"
  "docs/RLS_MATRIX.md"
  "docs/STORAGE_ACCESS.md"
  "docs/CI_CD.md"
  "docs/DEVELOPMENT_ACCOUNTS.md"
  "docs/plans/TYPED_DATA_LAYER.md"
  "docs/plans/TESTING_FOUNDATION.md"
  "docs/archive/FULL_REDESIGN_SECURITY_DATA_AUDIT_2026-10-01.md"
)

echo
echo "==> Checking expected documentation..."

MISSING=0

for file in "${KEEP_FILES[@]}"; do
  if [[ -f "$file" ]]; then
    printf 'OK      %s\n' "$file"
  else
    printf 'MISSING %s\n' "$file"
    MISSING=1
  fi
done

# ------------------------------------------------------------
# 11. Git validation
# ------------------------------------------------------------

echo
echo "==> Running git diff --check..."
git diff --check

echo
echo "============================================================"
echo "DOCS CLEANUP RESULT"
echo "============================================================"

git status --short

echo
echo "Current docs tree:"
find docs -maxdepth 2 -type f -name '*.md' | sort

echo
echo "Summary:"
echo "- Old completed remediation prompts removed."
echo "- Typed Data Layer moved to docs/plans/."
echo "- Testing Foundation moved to docs/plans/."
echo "- Full redesign audit archived."
echo "- Archive Markdown links repaired."
echo "- CI/CD seed documentation corrected."
echo "- Core current documentation preserved."
echo
echo "Branch: $BRANCH"

if [[ "$FOUND_OLD_REFS" -eq 1 ]]; then
  echo
  echo "WARNING: توجد references قديمة موضحة أعلاه وتحتاج مراجعة قبل commit."
fi

if [[ "$MISSING" -eq 1 ]]; then
  echo
  echo "WARNING: ملف أو أكثر من الملفات المتوقعة غير موجود."
  exit 2
fi

echo
echo "راجع التغييرات:"
echo "  git diff --stat"
echo "  git diff"
echo
echo "إذا كانت صحيحة:"
echo '  git add -A'
echo '  git commit -m "docs: clean obsolete remediation plans and archive historical audit"'
echo
echo "ثم عند رغبتك في رفع الـ branch:"
echo "  git push -u origin $BRANCH"