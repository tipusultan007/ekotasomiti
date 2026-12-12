import { defineConfig } from 'vite';

export default defineConfig({
    publicDir: false,
    build: {
        outDir: 'public/vendor',
        emptyOutDir: false,
        lib: {
            entry: 'resources/js/admin-bundle.js',
            name: 'EkotaAdminBundle',
            formats: ['iife'],
            fileName: () => 'admin-bundle.js',
        },
    },
});
