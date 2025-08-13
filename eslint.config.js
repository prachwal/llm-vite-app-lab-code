// For more info, see https://github.com/storybookjs/eslint-plugin-storybook#configuration-flat-config-format
import storybook from "eslint-plugin-storybook";

// ESLint configuration for React + TypeScript (Vite)
// See https://eslint.org/docs/latest/use/configure for details

import js from '@eslint/js';
import globals from 'globals';

/** @type {import('eslint').Linter.FlatConfig[]} */
export default [js.configs.recommended, {
  files: ['**/*.{ts,tsx}'],
  languageOptions: {
    parser: (await import('@typescript-eslint/parser')).default,
    parserOptions: {
      project: ['./tsconfig.eslint.json'],
      ecmaVersion: 'latest',
      sourceType: 'module',
      ecmaFeatures: { jsx: true },
    },
    globals: {
      ...globals.browser,
      ...globals.node,
    },
  },
  plugins: {
    '@typescript-eslint': (await import('typescript-eslint')).default,
    'react-hooks': (await import('eslint-plugin-react-hooks')).default,
    'react-refresh': (await import('eslint-plugin-react-refresh')).default,
  },
  rules: {
    // TypeScript rules
    'no-unused-vars': 'warn',
    // 'no-explicit-any': 'warn', // Uncomment if plugin exposes this rule
    '@typescript-eslint/explicit-function-return-type': 'off',
    '@typescript-eslint/no-inferrable-types': 'off',
    // React Hooks rules
    'react-hooks/rules-of-hooks': 'error',
    'react-hooks/exhaustive-deps': 'warn',
    // React Refresh (for Vite HMR)
    'react-refresh/only-export-components': [
      'warn',
      { allowConstantExport: true },
    ],
    // General JS rules
    'no-console': 'warn',
    'no-debugger': 'warn',
  },
}, {
  files: ['**/*.tsx'],
  rules: {
    // Allow JSX in .tsx files
    'react/jsx-uses-react': 'off',
    'react/react-in-jsx-scope': 'off',
  },
}, ...storybook.configs["flat/recommended"]];
