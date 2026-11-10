#!/usr/bin/env python3
"""Read Keytouch stacks and produce import manifests. Never changes AWS resources."""
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent
ACCOUNT = '856551316572'

def aws(*args):
    return json.loads(subprocess.check_output([
        'aws', *args, '--profile', 'keytouch-login', '--region', 'us-east-1',
        '--output', 'json', '--no-cli-pager'], text=True))

def label(name):
    return re.sub(r'(?<!^)(?=[A-Z][a-z])', '_', name).lower()

def main():
    identity = aws('sts', 'get-caller-identity')
    if identity['Account'] != ACCOUNT:
        raise SystemExit(f'Wrong AWS account: {identity["Account"]}')
    mapping = {
        'AWS::ApiGatewayV2::Api': 'aws_apigatewayv2_api',
        'AWS::ApiGatewayV2::Integration': 'aws_apigatewayv2_integration',
        'AWS::ApiGatewayV2::Route': 'aws_apigatewayv2_route',
        'AWS::ApiGatewayV2::Stage': 'aws_apigatewayv2_stage',
        'AWS::Lambda::Function': 'aws_lambda_function',
        'AWS::Lambda::Permission': 'aws_lambda_permission',
        'AWS::IAM::Role': 'aws_iam_role',
        'AWS::DynamoDB::Table': 'aws_dynamodb_table',
        'AWS::S3::Bucket': 'aws_s3_bucket',
        'AWS::S3::BucketPolicy': 'aws_s3_bucket_policy',
        'AWS::CloudFront::Distribution': 'aws_cloudfront_distribution',
        'AWS::CloudFront::OriginAccessControl': 'aws_cloudfront_origin_access_control',
        'AWS::SNS::Topic': 'aws_sns_topic',
        'AWS::Logs::LogGroup': 'aws_cloudwatch_log_group',
        'AWS::Logs::MetricFilter': 'aws_cloudwatch_log_metric_filter',
        'AWS::CloudWatch::Alarm': 'aws_cloudwatch_metric_alarm',
    }
    for env in ('staging', 'prod'):
        dest = ROOT / env
        dest.mkdir(exist_ok=True)
        snapshot = dest / '.migration'
        snapshot.mkdir(mode=0o700, exist_ok=True)
        stack = f'keytouch-cards-{env}'
        resources = aws('cloudformation', 'list-stack-resources', '--stack-name', stack)
        details = aws('cloudformation', 'describe-stacks', '--stack-name', stack)
        template = aws('cloudformation', 'get-template', '--stack-name', stack)
        for name, value in [('resources', resources), ('stack', details), ('template', template)]:
            (snapshot / f'{name}.json').write_text(json.dumps(value, indent=2) + '\n')
        items = resources['StackResourceSummaries']
        ids = {r['LogicalResourceId']: r['PhysicalResourceId'] for r in items}
        imports = []
        manifest = []
        def add(kind, name, resource_id, logical):
            address = f'{kind}.{name}'
            imports.append(f'import {{\n  to = {address}\n  id = {json.dumps(resource_id)}\n}}\n')
            manifest.append({'cloudformation': logical, 'address': address, 'id': resource_id})
        for r in items:
            kind = mapping[r['ResourceType']]
            rid = r['PhysicalResourceId']
            name = label(r['LogicalResourceId'])
            if kind.startswith('aws_apigatewayv2_') and kind != 'aws_apigatewayv2_api':
                rid = f'{ids["Api"]}/{rid}'
            elif kind == 'aws_lambda_permission':
                rid = f'{ids["ApiFunction"]}/{rid}'
            elif kind == 'aws_cloudwatch_log_metric_filter':
                rid = f'{ids["LogGroup"]}:{rid}'
            add(kind, name, rid, r['LogicalResourceId'])
            if kind == 'aws_s3_bucket':
                for extra in ('public_access_block', 'server_side_encryption_configuration'):
                    add(f'aws_s3_bucket_{extra}', name, rid, r['LogicalResourceId'])
                if r['LogicalResourceId'] == 'PhotoBucket':
                    add('aws_s3_bucket_versioning', name, rid, r['LogicalResourceId'])
            if kind == 'aws_iam_role':
                for policy in aws('iam', 'list-role-policies', '--role-name', rid)['PolicyNames']:
                    add('aws_iam_role_policy', f'{name}_{label(policy)}', f'{rid}:{policy}', r['LogicalResourceId'])
            if kind == 'aws_sns_topic':
                for index, sub in enumerate(aws('sns', 'list-subscriptions-by-topic', '--topic-arn', rid)['Subscriptions']):
                    arn = sub['SubscriptionArn']
                    if not arn.startswith('arn:'):
                        raise SystemExit(f'SNS subscription is not confirmed: {arn}')
                    add('aws_sns_topic_subscription', f'{name}_{index}', arn, r['LogicalResourceId'])
        (dest / 'imports.tf').write_text('\n'.join(imports))
        (dest / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
        (dest / 'providers.tf').write_text('''terraform {
  required_version = ">= 1.5, < 2.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  profile = "keytouch-terraform"
  shared_config_files = ["${path.module}/../aws-config"]
  allowed_account_ids = ["856551316572"]
}
''')
        print(f'{stack}: {len(items)} CloudFormation resources, {len(manifest)} Terraform imports')

if __name__ == '__main__':
    main()
