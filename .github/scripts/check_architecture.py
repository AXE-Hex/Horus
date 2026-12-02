#!/usr/bin/env python3
"""Check first-party state management and framework-neutral domain dependencies."""
from pathlib import Path
import re
import os
import subprocess
import sys

COMPETING_STATE_PACKAGES = frozenset({
    "bloc", "flutter_bloc", "provider", "get", "get_it", "mobx", "flutter_mobx", "signals",
})
DOMAIN_FRAMEWORK_PACKAGES = frozenset({
    "flutter", "flutter_riverpod", "hooks_riverpod", "riverpod", "riverpod_annotation",
    "supabase", "supabase_flutter",
})
DIRECTIVES = re.compile(r"^\s*(import|export|part)\s+([^;]+);", re.MULTILINE)
URIS = re.compile(r"['\"]([^'\"]+)['\"]")
COMMENTS_AND_STRINGS = re.compile(
    r"//[^\n]*|/\*[\s\S]*?\*/|'(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\""
)


def dependency_directives(source):
    # Preserve line counts so graph evidence points at the original source.
    source = COMMENTS_AND_STRINGS.sub(
        lambda token: ("\n" * token[0].count("\n") or " ") if token[0].startswith("/") else token[0],
        source,
    )
    for statement in DIRECTIVES.finditer(source):
        for uri in URIS.finditer(statement[2]):
            line = source.count("\n", 0, statement.start(2) + uri.start()) + 1
            yield uri[1], statement[1], line


def _directives(source):
    for uri, kind, _ in dependency_directives(source):
        if kind in {"import", "export"}:
            yield uri


def _target(root, path, uri):
    if uri.startswith("package:horus/"):
        target = root / "lib" / uri.removeprefix("package:horus/")
    elif ":" not in uri:
        target = path.parent / uri
    else:
        return None
    return Path(os.path.normpath(target))


def architecture_violations(root):
    violations = []
    for path in sorted((root / "lib").rglob("*.dart")):
        if path.name.endswith(".g.dart"):
            continue
        relative = path.relative_to(root)
        domain = "domain" in relative.parts[3:] and relative.parts[:2] == ("lib", "features")
        for uri in _directives(path.read_text(encoding="utf-8")):
            package = uri.removeprefix("package:").split("/")[0] if uri.startswith("package:") else None
            if package in COMPETING_STATE_PACKAGES:
                violations.append(f"{relative}: competing state/DI package: {package}")
            if domain and package in DOMAIN_FRAMEWORK_PACKAGES:
                violations.append(f"{relative}: domain depends on framework package: {package}")
            target = _target(root, path, uri)
            if not domain or target is None:
                continue
            try:
                dependency = target.resolve().relative_to(root.resolve()).parts
            except ValueError:
                violations.append(f"{relative}: domain dependency escapes repository: {uri}")
                continue
            feature_detail = dependency[:2] == ("lib", "features") and len(dependency) > 3 and dependency[3] in {"data", "presentation", "application"}
            if feature_detail or dependency[:3] == ("lib", "core", "data"):
                violations.append(f"{relative}: domain depends on implementation: {uri}")
    return violations


def main():
    root = Path(__file__).resolve().parents[2]
    violations = architecture_violations(root)
    if len(sys.argv) > 1:
        added = subprocess.check_output(
            ["git", "diff", "--name-only", "--diff-filter=A", sys.argv[1], "HEAD", "--", "lib"],
            cwd=root, text=True,
        ).splitlines()
        for name in added:
            path = root / name
            if path.is_file() and path.suffix == ".dart" and not path.name.endswith(".g.dart"):
                if len(path.read_text(encoding="utf-8").splitlines()) > 600:
                    violations.append(f"{name}: new source file exceeds the 600-line module guidance")
    if violations:
        raise SystemExit("\n".join(violations))
    print("Architecture: state/DI and domain dependency checks passed.")


if __name__ == "__main__":
    main()
