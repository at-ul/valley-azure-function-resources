import os
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
import merged_run


class MergeRunTests(unittest.TestCase):
    def test_applied_run_is_selected_by_exact_vcs_commit(self):
        sha = 'a' * 40
        applied = {'data': {'id': 'apply-ABC', 'attributes': {
            'status': 'finished', 'resource-additions': 9, 'resource-changes': 5,
            'resource-destructions': 0}}}
        workspace = {'data': {'attributes': {'auto-apply': True, 'vcs-repo': {'identifier': merged_run.REPO, 'branch': 'dev'}}}}
        listing = {'data': [{'id': 'run-ABC', 'relationships': {'configuration-version': {'data': {'id': 'cv-ABC'}}}}]}
        ingress = {'data': {'attributes': {'commit-sha': sha, 'branch': 'dev', 'identifier': merged_run.REPO, 'is-pull-request': False}}}
        run = {'data': {'attributes': {'plan-only': False, 'status': 'applied', 'actions': {'is-confirmable': False}}, 'relationships': {'apply': {'data': {'id': 'apply-ABC'}}, 'workspace': {'data': {'id': merged_run.WORKSPACE}}}}}
        with patch.dict(os.environ, {'MERGE_SHA': sha, 'TFC_TOKEN': 'dummy'}), \
             patch.object(merged_run, 'get_json', side_effect=[workspace, listing, ingress, run, applied]) as api, \
             patch('builtins.print') as output:
            self.assertEqual(merged_run.main(), 0)
            api.assert_called_with(merged_run.TFC + '/api/v2/applies/apply-ABC', 'dummy')
            self.assertEqual(output.call_args.args[-1],
                             'Terraform apply summary (apply-ABC):\nAdded: 9 | Changed: 5 | Destroyed: 0')
            run['data']['attributes'].update({'status': 'planned_and_finished', 'has-changes': False})
            api.side_effect = [workspace, listing, ingress, run]
            self.assertEqual(merged_run.main(), 0)
            self.assertIn('skipped apply', output.call_args.args[-1])

    def test_refuses_manual_apply(self):
        workspace = {'data': {'attributes': {'auto-apply': False, 'vcs-repo': {'identifier': merged_run.REPO, 'branch': 'dev'}}}}
        with patch.dict(os.environ, {'MERGE_SHA': 'a' * 40, 'TFC_TOKEN': 'dummy'}), \
             patch.object(merged_run, 'get_json', return_value=workspace), \
             patch.object(merged_run, 'apply_summary') as read:
            self.assertEqual(merged_run.main(), 1)
            read.assert_not_called()


if __name__ == '__main__':
    unittest.main()
