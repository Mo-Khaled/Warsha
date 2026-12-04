import { defineConfig } from 'orval';

export default defineConfig({
  warsha: {
    input: {
      target: './openapi/swagger.json',
      override: {
        transformer: './openapi/strip-api-prefix.cjs',
      },
    },
    output: {
      mode: 'tags-split',
      target: './src/generated/endpoints',
      schemas: './src/generated/model',
      client: 'react-query',
      httpClient: 'axios',
      clean: true,
      override: {
        mutator: {
          path: './src/client.ts',
          name: 'apiRequest',
        },
        query: {
          useQuery: true,
          useMutation: true,
          signal: true,
        },
      },
    },
  },
});
