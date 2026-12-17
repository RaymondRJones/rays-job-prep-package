# Reference: Ticketmaster (ticket booking)

Paraphrased from Hello Interview's breakdown: https://www.hellointerview.com/learn/system-design/problem-breakdowns/ticketmaster

This is one strong answer. Other designs are fine if the candidate defends them correctly.

## Requirements

**Functional (core):** view events; search for events; book tickets.
**Out of scope:** view my bookings; admins adding events; dynamic pricing.

**Non-functional (core):**
- Availability for search and viewing; consistency for booking (no double booking).
- Scale for popular events: 10 million users on one event.
- Low-latency search: under 500 ms.
- Read-heavy: about 100:1 read to write.

**Out of scope:** GDPR, fault tolerance, secure transactions, CI/CD, backups.

## Entities

Event, User, Performer, Venue (with a seat map), Ticket (event, seat, price, status), Booking (user, ticket IDs, total price, status). Booking is separate from Ticket so that several tickets can sit under one order with one payment status.

## API

- `GET /events/:eventId` → event, venue, performer, tickets (tickets drive the seat map)
- `GET /events/search?keyword&start&end&pageSize&page` → events
- `POST /bookings/:eventId` with `{ticketIds, paymentDetails}` → bookingId; later split into reserve and confirm

## High-level design

Client → API gateway (routing, auth, rate limiting) → three stateless services over one Postgres database:
- **Event Service** reads events, venues, performers.
- **Search Service** starts as a naive query on the events table, improved later.
- **Booking Service** owns bookings and tickets, and talks to Stripe.

Postgres is chosen for ACID; row-level locking or optimistic concurrency control prevents double booking. Sharing one database across services is defended explicitly, because the data is tightly coupled and needs transactions.

## Deep dives and solution quality

### Reserving a ticket during checkout
| Quality | Approach | Trade-off |
|---|---|---|
| Bad | Long-held `SELECT … FOR UPDATE` across the checkout | Ties up connections, contention, unclear state after crashes, poor UX on timeout |
| Good | `reserved` status + expiry timestamp, cleaned by a cron job | Tickets stay unavailable until the cron runs; cron failure hurts sales |
| Great | Implicit status: a ticket is available if `available`, or `reserved` and expired; reserve in one short transaction | Reads filter on two columns; needs an index; table harder for others to read |
| Great (chosen) | Redis lock per ticket with TTL: `SET ticketId userId NX EX <ttl>`; DB keeps only available and booked | Seat map must also read holds from Redis; lock is not the correctness guarantee |

Points a senior answer covers when choosing the Redis lock:
- **The database is still the final guard.** If Redis is down or a lock is lost, the conditional write (OCC or row lock) still allows only one buyer; the cost is a worse experience, not a double booking.
- **TTL expiring mid-payment:** the late payer's DB write fails and they are refunded; use a generous TTL or extend the lock when payment starts.
- **Seat map reads:** holds live in Redis, so the view path needs them too, for example a sorted set per event scored by expiry, or writing a reserved status to the DB as well.
- **Multiple tickets:** acquire all locks or release what was taken; a Lua script makes it atomic.
- **Payment:** client tokenizes the card with Stripe, server creates a payment intent, Stripe confirms by webhook; the webhook handler is idempotent and marks ticket sold and booking confirmed in one transaction.

Note that optimistic concurrency is part of the correct answer here, not a rejected alternative. Contention is per seat, not per event.

### Scaling the view path
Cache rarely-changing data (event, venue, performer) in Redis or Memcached, read-through, with invalidation on change and long TTLs for static data, short for availability. Stateless services scale horizontally behind a load balancer. Mention load balancing; it need not be drawn.

### Extreme demand
- **Good:** SSE to push seat-map changes. Fine for moderately popular events.
- **Great:** an admin-enabled virtual waiting queue in front of booking. A Redis sorted set ordered by arrival; users are admitted in batches and notified; admitted users are recorded (with a TTL) and the Booking Service rejects anyone not admitted.

### Search
| Quality | Approach |
|---|---|
| Naive | `LIKE '%term%'`: full table scan |
| Good | Indexes and query tuning; weak for partial text matches |
| Great | Full-text indexes in the database (Postgres `tsvector` + GIN) |
| Great | Elasticsearch, synced from Postgres with change data capture; fuzzy matching |

Repeated searches: cache results by query parameters with a TTL; better, use the search engine's own caches and CDN edge caching when results are not personalized.

So "SQL can't search" is not accurate: built-in full-text search is a legitimate great answer, and Elasticsearch should be justified by what it adds (fuzzy matching, ranking, scale) against the cost of running and syncing it.

## Bar per level for this question

- **Mid-level:** clear API and data model; a design that works for viewing and booking; double booking solved at least with status + expiry + cron.
- **Senior:** quick through the high-level design; detailed search optimization; double booking solved with a distributed lock or another quality option; popular events under high load addressed; scaling discussed with sharding and replication (some hints acceptable).
- **Staff+:** deep in 2 to 3 areas with well-reasoned, non-obvious solutions.

## Claims candidates often get wrong on this problem

| Claim | Accurate version |
|---|---|
| "Optimistic locking won't work, too many people want the same row" | Contention is per seat. A conditional update (`… WHERE status = 'available'`, or a version check) lets exactly one buyer win and is the final guard in every good solution. |
| "The Redis lock prevents double booking" | It holds the seat for the user. Locks can be lost (TTL expiry mid-payment, failover with asynchronous replication, outage), so the database write must still enforce one buyer. |
| "Atomicity means one transaction at a time" | Atomicity is all-or-nothing. Concurrent transactions not interfering is isolation. |
| "SQL has to full-scan for text search even with indexes" | True for `LIKE '%term%'` on a B-tree index. Postgres full-text (GIN on `tsvector`) and trigram indexes handle it without a scan. |
| "Pessimistic locking fails because of the number of users" | The problem is holding a row lock for a checkout lasting minutes, which ties up connections and blocks others. A short lock inside a quick transaction is fine. |
| "Stripe returns the result and we mark it sold" | Payment confirmation normally arrives asynchronously by webhook, which can be retried or delayed, so the handler must be idempotent and cope with a hold that has already expired. |
