module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'scope-enum': [
      2,
      'always',
      [
        'web',
        'api',
        'mobile',
        'core',
        'content',
        'infra',
        'docs',
        'specs',
        'plans',
        'ci',
        'repo',
        'agents',
      ],
    ],
  },
};
