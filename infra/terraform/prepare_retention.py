#!/usr/bin/env python3
"""Create retention-only templates from the saved live CloudFormation templates."""
import json
from copy import deepcopy
from pathlib import Path
from awscli.customizations.cloudformation.yamlhelper import yaml_parse

ROOT = Path(__file__).resolve().parent

def retained_template(body, logical_ids):
    original = yaml_parse(body) if isinstance(body, str) else body
    if set(original['Resources']) != set(logical_ids):
        raise ValueError('Template resources do not match the live inventory')
    result = deepcopy(original)
    for resource in result['Resources'].values():
        resource['DeletionPolicy'] = 'Retain'
        resource['UpdateReplacePolicy'] = 'Retain'
    # Only these two attributes may change; all properties must be identical.
    comparison = deepcopy(result)
    for logical, resource in comparison['Resources'].items():
        for attribute in ('DeletionPolicy', 'UpdateReplacePolicy'):
            if attribute in original['Resources'][logical]:
                resource[attribute] = original['Resources'][logical][attribute]
            else:
                resource.pop(attribute)
    assert comparison == original
    return json.dumps(result, indent=2)

def main():
    for env in ('staging', 'prod'):
        snapshot = ROOT / env / '.migration'
        body = json.loads((snapshot / 'template.json').read_text())['TemplateBody']
        items = json.loads((snapshot / 'resources.json').read_text())['StackResourceSummaries']
        ids = [r['LogicalResourceId'] for r in items]
        template = retained_template(body, ids)
        (snapshot / 'retain.json').write_text(template + '\n')
        print(f'{env}: Retain + UpdateReplacePolicy on {len(ids)} resources')

if __name__ == '__main__':
    main()
