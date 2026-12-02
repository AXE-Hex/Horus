#!/usr/bin/env python3
"""Trace Dart imports/exports; same-library parts are not import cycles."""
import argparse
import hashlib
import json
from pathlib import Path
from check_architecture import dependency_directives, _target
from architecture_inventory import owner, has_linked_parent


def strongly_connected_components(graph):
    indices, low_links, stack, active, components = {}, {}, [], set(), []

    def visit(node):
        indices[node] = low_links[node] = len(indices)
        stack.append(node)
        active.add(node)
        for target in sorted(graph.get(node, ())):
            if target not in indices:
                visit(target)
                low_links[node] = min(low_links[node], low_links[target])
            elif target in active:
                low_links[node] = min(low_links[node], indices[target])
        if low_links[node] == indices[node]:
            component = []
            while True:
                member = stack.pop()
                active.remove(member)
                component.append(member)
                if member == node:
                    break
            if len(component) > 1 or node in graph.get(node, ()):
                components.append(sorted(component))

    for node in sorted(graph):
        if node not in indices:
            visit(node)
    return sorted(components)


def dependency_graph(root):
    if (root / 'lib').is_symlink():
        raise ValueError('Source root is symlinked; explicit resolution is required.')
    paths = {p.relative_to(root).as_posix(): p for p in (root / 'lib').rglob('*.dart')
             if not p.name.endswith(('.g.dart', '.freezed.dart')) and not p.is_symlink()}
    graph = {name: set() for name in paths}
    edges, parts, missing, boundaries = [], [], [], []
    for name, path in sorted(paths.items()):
        for uri, kind, line in dependency_directives(path.read_text()):
            target = _target(root, path, uri)
            if target is None:
                continue
            if not target.is_relative_to(root) or has_linked_parent(root, target) or target.is_symlink():
                boundaries.append({'source': name, 'line': line, 'uri': uri, 'reason': 'Outside repository or symlink target; not traversed'})
                continue
            relative = target.relative_to(root).as_posix()
            if relative not in paths:
                if not target.exists():
                    missing.append({'source': name, 'line': line, 'target': relative})
                continue
            edge = {'source': name, 'line': line, 'target': relative,
                    'kind': kind, 'source_owner': owner(name), 'target_owner': owner(relative)}
            if kind == 'part':
                parts.append(edge)
            else:
                graph[name].add(relative)
                edges.append(edge)
    return {'source_hashes': {name: hashlib.sha256(path.read_bytes()).hexdigest() for name, path in sorted(paths.items())},
            'edges': edges, 'library_parts': parts, 'missing_targets': missing, 'boundary_exclusions': boundaries,
            'file_import_cycles': strongly_connected_components(graph),
            'scope': 'Non-generated Dart source imports/exports; parts grouped separately. Conditional branches are conservatively included; graph evidence requires semantic review.'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    arguments = parser.parse_args()
    report = dependency_graph(Path(__file__).resolve().parents[2])
    arguments.output.write_text(json.dumps(report, indent=2) + '\n')
    print(f"Dart files: {len(report['source_hashes'])}; import/export cycles: {len(report['file_import_cycles'])}; missing targets: {len(report['missing_targets'])}")


if __name__ == '__main__':
    main()
