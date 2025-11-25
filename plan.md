## Parameter:
- Cycle period: $T$
- External Phase shift: $D_0$
- H1 internal shift: $D_1$
- H2 internal shift: $D_2$

## Key frames:
- t*₁ = t_H1,RE,early  = 0.25 - D₀/2 - D₁/2 + (c₀ - c₁)
- t*₂ = t_H1,RE,late   = 0.25 - D₀/2 + D₁/2 + (c₀ + c₁)
- t*₃ = t_H2,RE,early  = 0.25 + D₀/2 - D₂/2 + (-c₀ - c₂)
- t*₄ = t_H2,RE,late   = 0.25 + D₀/2 + D₂/2 + (-c₀ + c₂)
- t*₅ = t_H1,FE,early  = 0.75 - D₀/2 - D₁/2
- t*₆ = t_H1,FE,late   = 0.75 - D₀/2 + D₁/2
- t*₇ = t_H2,FE,early  = 0.75 + D₀/2 - D₂/2
- t*₈ = t_H2,FE,late   = 0.75 + D₀/2 + D₂/2

## Sequence table
| # | Normalized Time (`t*`) | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 | Q8 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Beginning of Cycle** | `t* = 0` | Turn OFF | Turn ON | Turn ON | Turn OFF | Turn OFF | Turn ON | Turn ON | Turn OFF |
| 1 | `t*₁ = t_H1,RE,early*` | Turn ON | Turn OFF | - | - | - | - | - | - |
| 2 | `t*₂ = t_H1,RE,late` | - | - | Turn OFF | Turn ON | - | - | - | - |
| 3 | `t*₃ = t_H2,RE,early` | - | - | - | - | Turn ON | Turn OFF | - | - |
| 4 | `t*₄ = t_H2,RE,late` | - | - | - | - | - | - | Turn OFF | Turn ON |
| 5 | `t*₅ = t_H1,FE,early` | Turn OFF | Turn ON | - | - | - | - | - | - |
| 6 | `t*₆ = t_H1,FE,late` | - | - | Turn ON | Turn OFF | - | - | - | - |
| 7 | `t*₇ = t_H2,FE,early` | - | - | - | - | Turn OFF | Turn ON | - | - |
| 8 | `t*₈ = t_H2,FE,late` | - | - | - | - | - | - | Turn ON | Turn OFF |
| **End of Cycle** | `t* = 1` | Turn OFF | Turn ON | Turn ON | Turn OFF | Turn OFF | Turn ON | Turn ON | Turn OFF |
