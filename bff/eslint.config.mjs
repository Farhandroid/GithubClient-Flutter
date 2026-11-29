import tseslint from 'typescript-eslint';

export default tseslint.config(
  {
    ignores: ['node_modules/**', 'coverage/**', '.aws-sam/**', 'dist/**'],
  },
  ...tseslint.configs.recommended,
);
