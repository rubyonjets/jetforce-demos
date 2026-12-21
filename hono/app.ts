import { Hono } from 'hono'
import { serve } from '@hono/node-server'

const app = new Hono()
app.get('/', (c) => c.json({ message: 'Hello from Hono!' }))

serve({ fetch: app.fetch, hostname: '0.0.0.0', port: 8080 })
