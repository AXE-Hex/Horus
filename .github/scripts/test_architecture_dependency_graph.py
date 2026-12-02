"""Exercise dependency cycles and exact source spans using real Dart fixtures."""
from pathlib import Path
import tempfile
import unittest
from architecture_dependency_graph import dependency_graph


class DependencyGraphTests(unittest.TestCase):
    def test_distinguishes_cycles_parts_and_one_way_consumers(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            sources = {
                'lib/features/a/domain/a.dart': "// import 'ignored.dart';\nimport '../../b/domain/b.dart';\npart 'a_fields.dart';",
                'lib/features/a/domain/a_fields.dart': "part of 'a.dart';",
                'lib/features/b/domain/b.dart': "export '../../a/domain/a.dart';",
                'lib/consumer.dart': "import 'features/a/domain/a.dart';",
            }
            for relative, source in sources.items():
                path = root / relative
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(source)
            report = dependency_graph(root)
            self.assertEqual(report['file_import_cycles'], [[
                'lib/features/a/domain/a.dart', 'lib/features/b/domain/b.dart',
            ]])
            self.assertEqual(report['library_parts'][0]['line'], 3)
            edge = next(e for e in report['edges'] if e['source'].endswith('/a.dart'))
            self.assertEqual(edge['line'], 2)
            self.assertEqual(report['missing_targets'], [])

    def test_rejects_escaped_and_symlinked_dependencies_without_indexing_targets(self):
        with tempfile.TemporaryDirectory() as directory:
            parent = Path(directory)
            root = parent / 'repo'
            (root / 'lib').mkdir(parents=True)
            (parent / 'private.dart').write_bytes(b'\xffPRIVATE')
            secret = parent / 'secret'
            secret.mkdir()
            (secret / 'hidden.dart').write_bytes(b'\xffPRIVATE')
            (root / 'lib/external').symlink_to(secret, target_is_directory=True)
            (root / 'lib/client.dart').write_text(
                "import '../../private.dart';\n"
                "import 'package:horus/../../private.dart';\n"
                "import 'external/hidden.dart';")
            report = dependency_graph(root)
            self.assertEqual(set(report['source_hashes']), {'lib/client.dart'})
            self.assertEqual(len(report['boundary_exclusions']), 3)
            self.assertEqual(report['edges'], [])

    def test_retains_conditional_import_spans_and_missing_target_evidence(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'lib').mkdir()
            (root / 'lib/client.dart').write_text(
                "/* header\\nwith lines */\\nimport 'stub.dart'\\n  if (dart.library.io) 'native.dart';".replace('\\n', '\n'))
            report = dependency_graph(root)
            self.assertEqual({(e['target'], e['line']) for e in report['missing_targets']},
                             {('lib/stub.dart', 3), ('lib/native.dart', 4)})


if __name__ == '__main__':
    unittest.main()
