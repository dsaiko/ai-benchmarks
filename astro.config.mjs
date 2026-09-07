import { defineConfig } from 'astro/config';

// Deployed into the shared www.saiko.cz bucket under /ai-benchmarks/, like
// /ai, /tsp and /mars. A fixed base keeps generated URLs inside that sub-path;
// format:'file' + inline CSS make the output one self-contained index.html.
export default defineConfig({
  site: 'https://www.saiko.cz',
  base: '/ai-benchmarks',
  build: {
    format: 'file',
    inlineStylesheets: 'always',
  },
});
