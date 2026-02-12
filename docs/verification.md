# Verification

## Checklist (manual)

### Edge / Front Door
- HTTPS redirect habilitado
- WAF policy aplicada (Detection/Prevention conforme env)
- Headers de segurança presentes:
  - `Strict-Transport-Security`
  - `X-Content-Type-Options`
  - `X-Frame-Options`
  - `Referrer-Policy`
- Custom domain validado (TXT `_dnsauth` no Cloudflare) e CNAME apontando para o endpoint do Front Door

### Redirects
- API `GET /api/redirects?path=/...` retorna redirect quando existir
- Middleware redireciona corretamente (301/302/307/308) sem loop

### APIM
- CORS aplicado (origens permitidas)
- Rate limiting ativo
- `x-correlation-id` presente em respostas

### Secrets
- Nenhum segredo no repositório
- Variáveis `NEXT_PUBLIC_*` não contêm tokens/credenciais

### Observability
- Logs e métricas chegam no Log Analytics / App Insights

