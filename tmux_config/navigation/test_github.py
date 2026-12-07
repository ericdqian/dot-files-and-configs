import json
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from tmux_config.navigation import github


class GitHubTests(unittest.TestCase):
    def test_remote_identity_matches_ssh_and_https(self):
        for remote in ['git@github.com:Owner/Repo.git', 'https://github.com/Owner/Repo.git',
                       'ssh://git@github.com/Owner/Repo.git']:
            self.assertEqual(github.repository_identity(remote), 'github.com/owner/repo')

    def test_pr_resolves_head_repository_including_forks(self):
        with patch.object(github, 'run', return_value=json.dumps({
            'head': {'repo': {'full_name': 'Fork/Repo'}, 'ref': 'feature'}})) as request:
            self.assertEqual(github.resolve_pr('https://github.com/base/repo/pull/123/files'),
                             ('github.com/fork/repo', 'feature'))
        self.assertEqual(request.call_args.args[0], ['gh', 'api', 'repos/base/repo/pulls/123'])


if __name__ == '__main__':
    unittest.main()
