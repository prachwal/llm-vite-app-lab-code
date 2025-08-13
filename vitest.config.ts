// UWAGA: Testy uruchamiaj zawsze z katalogu głównego projektu!
// Wtedy setupFiles: ['src/test/setup.ts'] będzie działać poprawnie niezależnie od środowiska.
import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';

export default defineConfig({
    plugins: [react()],
    root: __dirname,
    test: {
        environment: 'jsdom',
        globals: true,
        setupFiles: ['src/test/setup.ts'],
        coverage: {
            reporter: ['text', 'html'],
            exclude: ['src/test/**', 'src/stories/**'],
        },
    },
});
