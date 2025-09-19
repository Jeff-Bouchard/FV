// backend/server.js
const express = require('express');
const multer = require('multer');
const { spawn } = require('child_process');
const path = require('path');
const app = express();
const upload = multer({ dest: 'uploads/' });

app.post('/validate', upload.single('file'), (req, res) => {
  const filePath = req.file.path;
  const fv = spawn('php', [path.join(__dirname, 'fv.php'), filePath]);
  let output = '';
  fv.stdout.on('data', data => output += data);
  fv.on('close', () => res.send(output));
});

app.listen(8086, () => console.log('Backend running on :8086'));
