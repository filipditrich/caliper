# Separate Training-session state axes

Training-session planning, execution, provider matching, and external publication use independent
state axes rather than one lifecycle enum. A completed session can legitimately remain unmatched,
need provider repair, or fail publication; combining these concerns would create an expanding set of
invalid or misleading states and couple the product's training truth to eventually consistent
external systems.
