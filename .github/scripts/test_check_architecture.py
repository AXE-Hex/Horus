"""Exercise forbidden and permitted dependency directives on real source fixtures."""
from pathlib import Path
import tempfile
import unittest
from check_architecture import architecture_violations


class ArchitectureGuardTests(unittest.TestCase):
    def setUp(self):
        self.workspace = tempfile.TemporaryDirectory()
        self.addCleanup(self.workspace.cleanup)
        self.root = Path(self.workspace.name)

    def source(self, relative, contents):
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(contents)

    def test_domain_rejects_framework_imports_and_conditional_exports(self):
        for package in ("flutter", "riverpod", "supabase_flutter"):
            with self.subTest(package=package):
                self.source("lib/features/academic/domain/course.dart", f"export 'course_stub.dart' if (dart.library.io) 'package:{package}/client.dart';")
                self.assertEqual(len(architecture_violations(self.root)), 1)

    def test_domain_rejects_relative_and_package_implementation_dependencies(self):
        for uri in ("../data/course.dart", "../presentation/course.dart", "../application/course.dart", "package:horus/core/data/db_row.dart"):
            with self.subTest(uri=uri):
                self.source("lib/features/academic/domain/course.dart", f"import '{uri}';")
                self.assertIn("domain depends on implementation", architecture_violations(self.root)[0])

    def test_competing_state_and_service_locator_imports_fail_in_presentation(self):
        for package in ("flutter_bloc", "provider", "get", "mobx", "get_it"):
            with self.subTest(package=package):
                self.source("lib/features/academic/presentation/screen.dart", f"import 'package:{package}/client.dart';")
                self.assertIn("competing state/DI", architecture_violations(self.root)[0])

    def test_frameworks_remain_permitted_outside_domain_and_comments_are_ignored(self):
        self.source("lib/features/academic/presentation/screen.dart", "import 'package:flutter/material.dart';\nimport 'package:flutter_riverpod/flutter_riverpod.dart';")
        self.source("lib/features/academic/domain/course.dart", "// import 'package:flutter/material.dart';\n/* export 'package:supabase_flutter/client.dart'; */\nimport 'dart:convert';\nimport 'package:horus/features/enrollment/domain/enrollment.dart';")
        self.assertEqual(architecture_violations(self.root), [])

    def test_comments_between_directive_tokens_do_not_hide_forbidden_imports(self):
        self.source("lib/features/academic/domain/course.dart", "import/* explanation */'package:flutter/material.dart';")
        self.assertIn("domain depends on framework package", architecture_violations(self.root)[0])

    def test_domain_dependency_cannot_escape_checkout(self):
        self.source("lib/features/academic/domain/course.dart", "import '../../../../../outside.dart';")
        self.assertIn("escapes repository", architecture_violations(self.root)[0])
