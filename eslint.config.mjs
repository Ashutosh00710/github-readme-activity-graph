// ESLint 9 flat config, ported from the former .eslintrc.js.
import tsPlugin from '@typescript-eslint/eslint-plugin';
import prettierRecommended from 'eslint-plugin-prettier/recommended';

export default [
    {
        ignores: ['eslint.config.mjs', 'src/createChart.ts', '__test__/**', 'script.js'],
    },
    ...tsPlugin.configs['flat/recommended'],
    prettierRecommended,
    {
        rules: {
            '@typescript-eslint/explicit-function-return-type': 'off',
            '@typescript-eslint/explicit-module-boundary-types': 'off',
            '@typescript-eslint/no-explicit-any': 'off',
        },
    },
];
