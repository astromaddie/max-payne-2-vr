# SPDX-License-Identifier: MIT
import importlib.util
import os
import unittest

spec = importlib.util.spec_from_file_location("entry", os.path.join(os.path.dirname(__file__), "install-library-entry.py"))
entry = importlib.util.module_from_spec(spec)
spec.loader.exec_module(entry)

WRAPPER = "/home/steamos/.local/share/mp2vr/mp2vr-launch.sh"
CONFIG = '''"UserLocalConfigStore"
{
\t"Software"
\t{
\t\t"Valve"
\t\t{
\t\t\t"Steam"
\t\t\t{
\t\t\t\t"apps"
\t\t\t\t{
\t\t\t\t\t"620"
\t\t\t\t\t{
\t\t\t\t\t\t"LaunchOptions"\t\t"-x"
\t\t\t\t\t}
\t\t\t\t\t"12150"
\t\t\t\t\t{
\t\t\t\t\t\t"LastPlayed"\t\t"1"
\t\t\t\t\t\t"cloud"
\t\t\t\t\t\t{
\t\t\t\t\t\t\t"LaunchOptions"\t\t"no"
\t\t\t\t\t\t}
\t\t\t\t\t}
\t\t\t\t}
\t\t\t}
\t\t}
\t}
}
'''


class LaunchOptions(unittest.TestCase):
    def test_add_is_idempotent_and_undone(self):
        added = entry.edit_launch_options(CONFIG, 12150, entry.wrapper_options(WRAPPER))
        self.assertIn('"LaunchOptions"\t\t"\\"%s\\" %%command%%"' % WRAPPER, added)
        self.assertIn('"LaunchOptions"\t\t"no"', added)
        self.assertIn('"-x"', added)
        self.assertEqual(added, entry.edit_launch_options(added, 12150, entry.wrapper_options(WRAPPER)))
        removed = entry.edit_launch_options(added, 12150, entry.unwrap_options(WRAPPER))
        self.assertNotIn("mp2vr-launch", removed)

    def test_keeps_the_players_own_options(self):
        text = CONFIG.replace('"LastPlayed"\t\t"1"', '"LastPlayed"\t\t"1"\n\t\t\t\t\t\t"LaunchOptions"\t\t"FOO=1 %command% -w"')
        added = entry.edit_launch_options(text, 12150, entry.wrapper_options(WRAPPER))
        self.assertIn('FOO=1 \\"%s\\" %%command%% -w' % WRAPPER, added)

    def test_replaces_an_existing_wrapper_instead_of_nesting(self):
        old = "/home/steamos/.local/share/mp2vr/mp2vr-launch.sh"
        new = "/tmp/mp2vr-test/mp2vr-launch.sh"
        for existing, expected in (('\\"%s\\" %%command%%' % old, '\\"%s\\" %%command%%' % new),
                                   ('FOO=1 \\"%s\\" %%command%% -w' % old, 'FOO=1 \\"%s\\" %%command%% -w' % new),
                                   ('%s %%command%%' % old, '\\"%s\\" %%command%%' % new)):
            text = CONFIG.replace('"LastPlayed"\t\t"1"', '"LastPlayed"\t\t"1"\n\t\t\t\t\t\t"LaunchOptions"\t\t"%s"' % existing)
            out = entry.edit_launch_options(text, 12150, entry.wrapper_options(new))
            self.assertIn('"LaunchOptions"\t\t"%s"' % expected, out)
            self.assertNotIn(old, out)

    def test_unknown_app(self):
        self.assertIsNone(entry.edit_launch_options(CONFIG, 999, entry.wrapper_options(WRAPPER)))


if __name__ == "__main__":
    unittest.main()
