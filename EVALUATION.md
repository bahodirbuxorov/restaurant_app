# BitePlate — Technical Evaluation

*(Task 3c, Distinction criterion — ~380 words)*

## Were the three mandatory patterns the best fit?

**Command** was a clean win for the kitchen queue. The brief explicitly demands `execute()`/`undo()` and "reprioritise" semantics, which is the textbook GoF Command intent. The only alternative I considered was a plain event log with reverse-application functions, but that would duplicate the receiver wiring across every UI call-site; the Command abstraction keeps `KitchenQueue` ignorant of what each entry actually does. **Strategy** for pricing is similarly canonical — the brief states pricing must "switch at runtime" and that new pricing modes must be addable "with minimal code changes", which is the OCP guarantee Strategy provides; a configuration-map alternative would couple the `Bill` class to every discount rule. **Singleton** for `OrderHistoryLog` is more contentious. The brief mandates "one global order history log", which is the textbook trigger, but in production I would prefer dependency injection of a single instance via the IoC container rather than a globally-reachable static. The compromise I shipped (private constructor + `static final` field, accessed exclusively through `OrderHistoryLog.instance`) gives the brief what it asks for while keeping the call-site obvious.

## Singleton trade-offs

**Testability:** the static accessor cannot be swapped for a stub, so any unit test that touches code reading from `OrderHistoryLog.instance` accumulates state across tests. Mitigation: I could expose a package-private `resetForTests()`, but I chose to keep the API minimal — the in-memory prototype has no test suite yet, and adding a reset hook for hypothetical tests would have been speculative scope creep. **Thread safety:** Dart's single-threaded event loop means I do not need a `synchronized` block around `_records.add(...)`. The moment this code runs in an isolate that publishes events to other isolates (e.g. a background sync worker for the franchise scenario below), I would need to switch to an isolate-safe message-passing wrapper or a `Mutex` from `package:synchronized`.

## Scaling to 50 franchises with one central database

The Singleton goes first. A chain log cannot live in app memory, so `OrderHistoryLog` becomes an interface, with a Firestore/Postgres-backed implementation injected per-app. The pricing **Strategy** is the most reusable — strategies become configuration rows in the central DB and are streamed into each branch. The **Command** queue is fine locally but needs durable persistence (Outbox pattern + event sourcing) so kitchen actions survive a crash. The **Observer** notifiers stay process-local but graduate to a Pub/Sub backbone (e.g. Kafka topics per restaurant) so manager dashboards across the chain can subscribe. The **Factory** pattern (Scenario C in the brief) becomes the right answer for branch-specific menu instantiation.
