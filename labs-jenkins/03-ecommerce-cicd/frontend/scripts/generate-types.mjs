import { createServer } from 'vite'

const server = await createServer({
  server: {
    middlewareMode: true,
    watch: null,
  },
})

await server.close()
