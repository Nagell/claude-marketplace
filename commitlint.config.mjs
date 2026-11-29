// Release Please reads every commit on main to pick the version bump, so each
// one must be a conventional commit. Checked in CI (.github/workflows/commitlint.yml)
// and, optionally, locally (.githooks/commit-msg).
export default {
  extends: ['@commitlint/config-conventional'],
  rules: {
    // Subjects often start with a proper noun (Ctrl, Herdr, LazyVim)
    'subject-case': [0],
    // Bodies carry long URLs and unwrapped lines; Release Please ignores them
    'body-max-line-length': [0],
    'footer-max-line-length': [0],
  },
};
