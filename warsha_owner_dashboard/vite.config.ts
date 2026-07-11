import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';
import { fileURLToPath, URL } from 'node:url';

export default defineConfig(({ mode }) => {
  const environment = loadEnv(mode, process.cwd(), 'VITE_');
  const apiOrigin = environment.VITE_API_URL ? new URL(environment.VITE_API_URL).origin : undefined;

  return {
    plugins: [react()],
    resolve: { alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) } },
    server: apiOrigin ? { proxy: { '/api': { target: apiOrigin, changeOrigin: true } } } : undefined,
  };
});
