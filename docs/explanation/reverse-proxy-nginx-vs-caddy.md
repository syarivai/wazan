---
title: Reverse proxy — nginx vs Caddy
description: What a reverse proxy does in Wazan's single-server setup, how nginx and Caddy differ, and why nginx was chosen for M1.
category: explanation
---

# Reverse proxy: nginx vs Caddy

A reverse proxy is the one process on the server that listens on ports 80 and 443. It terminates TLS, serves the
static web client, forwards `/api/*` to the Fastify process on `localhost:3000`, adds security headers, and
writes the access log. Everything behind it is reachable only from localhost. Without one, the Node process
itself would have to handle certificates, static files and public exposure — possible, and wrong.

## The two candidates

|                         | nginx                                                                                                                                          | Caddy                                                                                                                        |
| ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| Age, footprint          | 2004; C; the most deployed web server in the world; what bank-monolith's `fe-salman` ships with                                                | 2015; Go; single static binary                                                                                               |
| TLS                     | Manual: you install **certbot**, which obtains a Let's Encrypt certificate, edits the config, and installs a renewal timer. You see every step | **Automatic**: name the domain in the config and Caddy obtains, installs and renews the certificate itself. HTTPS by default |
| Configuration           | `nginx.conf` with `server` and `location` blocks; verbose, explicit, enormous body of examples                                                 | `Caddyfile`; a few lines for the common case; JSON API for everything else                                                   |
| HTTP/3, modern defaults | HTTP/2 on; HTTP/3 needs a recent build; sane TLS ciphers need copying from a generator                                                         | HTTP/2 and HTTP/3 on by default; TLS settings follow current best practice without configuration                             |
| Reloads                 | `nginx -s reload`; config test with `nginx -t`                                                                                                 | Zero-downtime reload built in                                                                                                |
| Ecosystem               | Modules, tutorials, every hosting guide; what you will meet at work and in incident post-mortems                                               | Smaller; plugins compiled in; fewer people to ask                                                                            |
| What it teaches         | How TLS issuance and renewal actually work; how a classic web server is configured; skills that transfer to any job                            | How a modern server abstracts those away; less of the mechanism                                                              |

## Example of the same job

nginx (plus certbot, which adds the `ssl_*` lines and the renewal timer):

```nginx
server {
  listen 80;
  server_name wazan.example;
  return 301 https://$host$request_uri;
}
server {
  listen 443 ssl http2;
  server_name wazan.example;
  ssl_certificate     /etc/letsencrypt/live/wazan.example/fullchain.pem;
  ssl_certificate_key /etc/letsencrypt/live/wazan.example/privkey.pem;
  root /srv/wazan/web;
  location /api/ { proxy_pass http://127.0.0.1:3000; proxy_set_header Host $host; }
  location /     { try_files $uri /index.html; }
}
```

Caddy:

```caddyfile
wazan.example {
  root * /srv/wazan/web
  handle /api/* { reverse_proxy 127.0.0.1:3000 }
  handle { try_files {path} /index.html; file_server }
}
```

Both do the same thing. Caddy's version is shorter because TLS is implicit.

## Decision

**nginx + certbot for M1** (recorded in ADR-0011 when the provisioning plan starts). The reason is the project's
primary goal: the author wants to learn what runs in production, and nginx is what he will find there — at
work, in every hosting guide, in every outage write-up. Doing certificate issuance by hand once, and watching the
renewal timer fire, is a lesson Caddy would skip.

Caddy stays the named alternative. If nginx configuration starts eating evenings that should go to the app, the
swap is an afternoon: the proxy is a thin layer and the app does not know which one is in front of it. A second
pass with Caddy after M1 is also a fine way to see what it abstracts, once the mechanism is understood.
