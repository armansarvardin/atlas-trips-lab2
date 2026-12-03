const jsonServer = require('json-server');
const fs = require('node:fs');
const path = require('node:path');
const https = require('node:https');
const dir = __dirname;
const db = path.join(dir, 'db.json');
if (!fs.existsSync(db)) fs.copyFileSync(path.join(dir, 'seed.json'), db);
const app = jsonServer.create();
app.use(jsonServer.bodyParser);
const router = jsonServer.router(db);
require('./session.cjs')(app, router);
app.use(router);
const bind = process.env.BIND_HOST || '127.0.0.1';
app.listen(3182, bind, () => console.log('HTTP trips mock on port 3182'));
const certPath = path.join(dir, '.tls', 'cert.pem');
if (fs.existsSync(certPath)) {
  https.createServer({key: fs.readFileSync(path.join(dir,'.tls','key.pem')), cert: fs.readFileSync(certPath)},app)
    .listen(3443,bind,()=>console.log('HTTPS trips mock on port 3443'));
}
