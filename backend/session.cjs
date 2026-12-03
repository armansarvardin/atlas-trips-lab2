// Local classroom mock. A real deployment should replace this demo sign-in.
const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const file = path.join(__dirname, '.sessions.json');
const sessions = fs.existsSync(file) ? JSON.parse(fs.readFileSync(file)) : {};
module.exports = function sessionRoutes(app, router) {
  app.post('/session', (req, res) => {
    const email = String(req.body.email || '').trim().toLowerCase();
    if (!/^\S+@\S+\.\S+$/.test(email) || String(req.body.password || '').length < 8 || email === 'blocked@example.org') {
      return res.status(401).json({error:'Demo login rejected'});
    }
    const token = crypto.randomBytes(32).toString('hex');
    sessions[token] = email;
    const tmp = file + '.tmp';
    fs.writeFileSync(tmp, JSON.stringify(sessions), {mode:0o600});
    fs.renameSync(tmp,file);
    res.json({token});
  });
  app.use((req,res,next) => {
    const match = /^\/trips(?:\/([a-zA-Z0-9_-]+))?\/?$/.exec(req.path);
    if (!match) return res.sendStatus(404);
    const token = /^Bearer ([a-f0-9]{64})$/.exec(req.get('authorization') || '')?.[1];
    if (!token || !Object.hasOwn(sessions, token)) return res.sendStatus(401);
    const user = sessions[token];
    const id = match[1];
    if (id) {
      const trip = router.db.get('trips').find(row => String(row.id) === id).value();
      if (!trip || trip.owner !== user) return res.sendStatus(404);
    }
    if (req.method === 'GET' && !id) req.query.owner = user;
    if (['POST','PUT','PATCH'].includes(req.method)) {
      delete req.body.id;
      req.body.owner = user;
    }
    next();
  });
};
