# Isolate Strava from AI processing

No Strava API data or derivative may enter assistant context or cross-source analytics because the
current Strava API Policy expressly prohibits using its API data to operate AI and combining it with
other customer data. Any optional publishing or display adapter must remain behind a technically
enforced non-AI boundary and is included only after a terms review confirms the exact behavior.
Initially WHOOP records physiology and publishes its activity to Strava outside the product, while
the product owns detailed training results and links only the corresponding WHOOP aggregate. A
future isolated product publisher may replace WHOOP-to-Strava publication, but it must never return
Strava data to the assistant.

Each Training session has exactly one Publication route. Until the isolated publisher is approved,
the product may provide reminders and deterministic manual repair data but does not create a second
Strava activity alongside WHOOP.
