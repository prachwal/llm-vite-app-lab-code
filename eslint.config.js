// ESLint configuration for React 19 + TypeScript (Vite)
// Modern flat config format for ESLint 9+
// See https://eslint.org/docs/latest/use/configure for details

import js from '@eslint/js';
import tseslint from 'typescript-eslint';
import globals from 'globals';
import reactHooks from 'eslint-plugin-react-hooks';
import reactRefresh from 'eslint-plugin-react-refresh';
import storybook from 'eslint-plugin-storybook';

/** @type {import('eslint').Linter.FlatConfig[]} */
export default [
  // Base JavaScript recommended rules
  js.configs.recommended,

  // TypeScript ESLint recommended rules
  ...tseslint.configs.recommended,

  // Main configuration for TypeScript files
  {
    files: ['**/*.{ts,tsx}'],
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'module',
      globals: {
        ...globals.browser,
        ...globals.node,
      },
      parserOptions: {
        project: ['./tsconfig.eslint.json'],
        ecmaFeatures: {
          jsx: true,
        },
      },
    },
    plugins: {
      'react-hooks': reactHooks,
      'react-refresh': reactRefresh,
    },
    rules: {
      // TypeScript specific rules
      '@typescript-eslint/no-unused-vars': ['warn', {
        argsIgnorePattern: '^_',
        varsIgnorePattern: '^_'
      }],
      '@typescript-eslint/no-explicit-any': 'warn',
      '@typescript-eslint/explicit-function-return-type': 'off',
      '@typescript-eslint/no-inferrable-types': 'off',
      '@typescript-eslint/prefer-const': 'error',

      // React Hooks rules
      'react-hooks/rules-of-hooks': 'error',
      'react-hooks/exhaustive-deps': 'warn',

      // React Refresh (Vite HMR compatibility)
      'react-refresh/only-export-components': [
        'warn',
        { allowConstantExport: true },
      ],

      // General JavaScript rules
      'no-console': 'warn',
      'no-debugger': 'warn',
      'no-var': 'error',
      'prefer-const': 'error',
      'eqeqeq': ['error', 'always'],

      // Disable conflicting base rules that are handled by TypeScript
      'no-unused-vars': 'off', // Use @typescript-eslint/no-unused-vars instead
      'no-redeclare': 'off',   // Use @typescript-eslint/no-redeclare instead
      'no-use-before-define': 'off', // Use @typescript-eslint/no-use-before-define instead
    },
  },

  // Configuration specifically for test files
  {
    files: ['**/*.test.{ts,tsx}', '**/*.spec.{ts,tsx}', 'src/test/**/*.{ts,tsx}'],
    rules: {
      // Allow console in tests
      'no-console': 'off',
      // Allow any in test files for mocking
      '@typescript-eslint/no-explicit-any': 'off',
    },
  },

  // Configuration for Vite config files
  {
    files: ['vite.config.{ts,js}', '*.config.{ts,js}'],
    languageOptions: {
      globals: {
        ...globals.node,
      },
    },
    rules: {
      // Allow console in config files
      'no-console': 'off',
      // Config files might use require/import patterns
      '@typescript-eslint/no-var-requires': 'off',
    },
  },

  // Storybook configuration
  ...storybook.configs['flat/recommended'],

  // Override for Storybook files
  {
    files: ['**/*.stories.{ts,tsx}', '**/*.story.{ts,tsx}'],
    rules: {
      // Stories might export non-component constants
      'react-refresh/only-export-components': 'off',
      // Allow any in story args/parameters
      '@typescript-eslint/no-explicit-any': 'off',
    },
  },
];