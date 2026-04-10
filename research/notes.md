# FLS Lab — Open Questions & Paper Summaries

## Open Questions

| # | Question | Status | Notes |
|---|----------|--------|-------|
| 1 | Battery handoff | **UNADDRESSED** | SwarMer claims "resilient to FLSs leaving to charge" but describes NO handoff protocol. Treated as failure, not graceful departure. Reliability Groups handles involuntary failures only. Neither addresses what happens when FLS returns from charging. |
| 2 | Real-world hardware gap | **PARTIALLY ADDRESSED** | Swazure addresses sensor blind ranges with cooperation. Sensor evaluation paper tested UWB/IR/ultrasonic. Lab has real drone hardware (Crazyflie swarms, force experiments with Vicon localization). BUT: SwarMer algorithm itself still runs on Python emulator on AWS, not on real FLS drones. Full-scale shape rendering on physical FLSs hasn't been demonstrated. |
| 3 | Scalability | **WEAKLY ADDRESSED** | Claims "scales to large numbers" but provides NO quantitative data. Swarical claims 2x faster but no scalability analysis. |
| 4 | Collision-free path planning | **UNADDRESSED** | Neither SwarMer nor Reliability Groups discusses this. Separate work on "collision-free passage through openings" exists (Zhu & Ghandeharizadeh) but NOT integrated. |
| 5 | Centralized vs decentralized | **ADDRESSED** | Reliability Groups explicitly finds centralized (k-means) superior to decentralized (CANF). This creates tension: SwarMer is fully decentralized but centralized might be better. |
| 6 | THAW reset | **NOT IN PAPERS** | `THAW_SWARM` only in code, never published or analyzed. |

---

## Paper Summaries

### SwarMer (Holodecks '23)
[NSF PAR](https://par.nsf.gov/biblio/10477492) · [arXiv](https://arxiv.org/abs/2312.04571)

Decentralized localization via probabilistic challenge/accept/merge protocol. FLSs gossip over UDP multicast, merge into one swarm, move to individual gtl positions. Resilient to packet loss, failures, and battery departure (claimed). Key: inter-FLS relationship effect compensates for simple individual units.

### Swarical (ACM MM '24)
[NSF PAR](https://par.nsf.gov/biblio/10552379) · [DOI](https://doi.org/10.1145/3664647.3681080)

Hierarchical localization. Divides volume into cells, tree structure for localization. FLSs only localize relative to nearby anchors. 2x faster than SwarMer, same accuracy.

### Swazure (Holodecks '24)
[NSF PAR](https://par.nsf.gov/biblio/10612533) · [DOI](https://doi.org/10.61981/ZFSH2403)

Cooperative relative pose measurement. Sensors have blind ranges (can't measure very close distances). FLSs cooperate (move around) to compensate. "Physical data independence" — point cloud data independent of sensor hardware. Move Obstructing technique superior.

### Reliability Groups (ACM MMSys '24)
[NSF PAR](https://par.nsf.gov/biblio/10552383) · [DOI](https://doi.org/10.1145/3625468.3647606)

Fault tolerance via standby FLSs. Groups of G FLSs with dark standbys that fly in on failure. Centralized k-means group formation > decentralized CANF (centralized produces tighter groups = faster standby response). Also handles FoV obstruction from dark standbys.

### Dronevision (arXiv 2308.10121)
[arXiv](https://arxiv.org/abs/2308.10121)

Vision paper for desk-sized 3D testbed. Aims to shrink room-sized drone labs to a cube < $10K. Hardware + localization technique for developing FLS algorithms in office without lab reservation.

---

## Algorithm Walkthrough — SwarMer

### Architecture
- **Server** — loads point cloud, assigns each FLS a `gtl` (ground truth location = target 3D point), monitors swarm count, sends `THAW_SWARM` to reset rounds.
- **WorkerProcess** — one process per FLS, runs on AWS/cloudlab (not real drones). Contains: `StateMachine` (decision logic), `NetworkThread` (receives UDP multicast), `HandlerThread` (drives state machine).
- **Why AWS?** — Point clouds can have thousands of points = thousands of Python processes. Laptops can't handle this. AWS = horizontal scaling.

### FLS State Machine (5 states)

| State | Meaning |
|-------|---------|
| `AVAILABLE` | Idle, periodically challenges other FLSs |
| `WAITING` | Waiting after accepting a challenge |
| `BUSY_ANCHOR` | Acting as anchor for a challenger (stays put) |
| `BUSY_LOCALIZING` | Localizing relative to an anchor (moves) |
| `DEPLOYING` | Moving to starting position at round start |

### The Merge Protocol

1. `AVAILABLE` FLS broadcasts `CHALLENGE_INIT` to neighbors in radio range
2. Lower swarm_id wins — that FLS becomes **anchor**, higher ID becomes **localizer**
3. Localizer computes movement: `v = (localizer.gtl - anchor.gtl) - (localizer.el - anchor.el)` → moves by `v` toward its own gtl
4. Localizer sends periodic `LEASE_RENEW` to anchor (liveness check)
5. On completion, both adopt lower swarm_id, return to `AVAILABLE`
6. Repeat until all FLSs share one swarm_id

### Key Design Decisions

- **Radio range** — controls locality; bounds message fan-out; mimics physical drone constraints
- **gtl is absolute** — assigned by server at startup; each FLS has independent target
- **swarm_id is organizational** — temporary identity for the merge process, irrelevant after convergence
- **No leader election** — deterministic ordering by swarm_id
- **Lease mechanism** — handles localizer crash during merge; anchor doesn't wait forever
- **THAW_SWARM** — resets all FLSs simultaneously (new round); enables animated sequences; only in code, not published

### Resilience Mechanisms in Code
- `DROP_PROB_SENDER` / `DROP_PROB_RECEIVER` — simulate packet loss
- `FAILURE_TIMEOUT` — FLS can be marked failed, re-deployed
- `thaw_ids` — duplicate `THAW_SWARM` messages ignored
- Message deduplication via `latest_message_id[msg.fid]`


- metadata about each experiemnt
- collect frame data from each drone along with other telemetry
- generate embeddings and store.
- query with LLM
- needs to run as a Python client. Will run on orchestrator.
- Python as a client library.
- orchestrator is a standalone program which is run on laptops of students
- client needs to run on daemon
- client needs to handle network loss on laptop
- directory structure of current date and time for experiment name
- google drive for storage since its free.
- each experiment is around 50MB including frames from one camera and telemetry from all drones
- generate embeddings and store in directory structure on google drive as json files
- visualize the data. calendar to show experiements run
- experiemtns are of two types - interaction and illumination
- experimental metadata, click to drill down and view all the data of each experiment.
- all data is stored temporarily on orchestrator. CLI tool to grab two locations and get them out to server.
- run server wherever i want. 

use cases for data
- designing new drones
- fls' allow you to touch drones. user safety is important. figure out how to make system more safe.
