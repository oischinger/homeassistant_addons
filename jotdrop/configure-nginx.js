const fs = require('node:fs');

const options = JSON.parse(fs.readFileSync('/data/options.json', 'utf8'));
const certFile = options.SSL_CERTFILE || '';
const keyFile = options.SSL_KEYFILE || '';
const outputFile = '/etc/nginx/direct-ssl.conf';

if (!certFile || !keyFile) throw new Error('SSL_CERTFILE and SSL_KEYFILE are required for direct HTTPS access.');

function validateSslPath(path, optionName) {
  if (!/^\/ssl\/[A-Za-z0-9._/-]+$/.test(path) || path.split('/').includes('..')) {
    throw new Error(`${optionName} must be a file path under /ssl using only letters, numbers, dots, underscores, hyphens, and slashes.`);
  }
  try {
    if (!fs.statSync(path).isFile()) throw new Error();
    fs.accessSync(path, fs.constants.R_OK);
  } catch {
    throw new Error(`${optionName} must point to a readable file.`);
  }
}

validateSslPath(certFile, 'SSL_CERTFILE');
validateSslPath(keyFile, 'SSL_KEYFILE');

fs.writeFileSync(outputFile, `server {
    listen 8443 ssl;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_certificate ${certFile};
    ssl_certificate_key ${keyFile};

    location / {
        include /etc/nginx/nginx-proxy-location.conf;
    }
}
`);
