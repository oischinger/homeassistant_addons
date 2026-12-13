const fs = require('node:fs');

const options = JSON.parse(fs.readFileSync('/data/options.json', 'utf8'));
const certFile = options.SSL_CERTFILE || '';
const keyFile = options.SSL_KEYFILE || '';
const outputFile = '/etc/nginx/direct-ssl.conf';

if (Boolean(certFile) !== Boolean(keyFile)) {
  throw new Error('Configure both SSL_CERTFILE and SSL_KEYFILE, or leave both empty.');
}

if (!certFile) {
  fs.writeFileSync(outputFile, '');
  process.exit(0);
}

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
    absolute_redirect off;

    location / {
        set $ingress_path $http_x_ingress_path;
        include /etc/nginx/nginx-proxy-location.conf;
    }
}
`);
