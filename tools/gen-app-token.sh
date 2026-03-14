#!/bin/bash

if [ -z "$1" ]; then
  echo "Uso: gen-app-token.sh TENANT_ID"
  exit 1
fi

TENANT_ID="$1"
SECRET="devsecret123"
TTL=3600

node -e "
const crypto = require('crypto');

function b64url(obj){
  return Buffer.from(JSON.stringify(obj))
    .toString('base64')
    .replace(/=/g,'')
    .replace(/\+/g,'-')
    .replace(/\//g,'_');
}

const now = Math.floor(Date.now()/1000);

const header = { alg: 'HS256', typ: 'JWT' };
const payload = {
  tenant_id: '$TENANT_ID',
  roles: ['APP'],
  iat: now,
  exp: now + $TTL
};

const unsigned = b64url(header) + '.' + b64url(payload);
const signature = crypto.createHmac('sha256', '$SECRET')
  .update(unsigned)
  .digest('base64')
  .replace(/=/g,'')
  .replace(/\+/g,'-')
  .replace(/\//g,'_');

console.log(unsigned + '.' + signature);
"
