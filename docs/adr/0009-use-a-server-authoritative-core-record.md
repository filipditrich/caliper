# Use a server-authoritative core record

The encrypted product backend is the sole authority for durable athlete, training, nutrition,
coaching, and imported-provider records. Web and future native clients may keep bounded caches or
pending writes for resilience, but they do not become parallel authorities. WHOOP webhooks and
secret custody, automatic Caliper transfer, shared web/iPhone access, and one coherent assistant
history require a trusted coordination point; a local-only design cannot satisfy them, while a
full local-first conflict model adds complexity without an agreed multi-device offline requirement.
The private service will use familiar managed cloud infrastructure over authenticated public HTTPS;
regional residency is not a product requirement, and availability will not depend on a home server
or VPN.
