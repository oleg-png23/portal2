// Simple static file server for development
const { serve } = require('bun');

serve({
  port: 3000,
  fetch(req) {
    const url = new URL(req.url);
    const filePath = url.pathname === '/' ? '/index.html' : url.pathname;
    
    return new Response(Bun.file(`.${filePath}`));
  }
});

console.log('🏖️ Beach Paradise server running on http://localhost:3000');