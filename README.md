# Optimal Sizing and Placement of DG and Capacitor in Radial Distribution Network Using DTBO

## Overview
This project investigates the optimal sizing and placement of Distributed Generation (DG) units and capacitor banks in radial distribution networks using the **Driving Training-Based Optimization (DTBO)** algorithm.

The main objective is to minimize active power losses and improve the voltage profile through optimal allocation of DG units and capacitor banks while satisfying distribution network operating constraints.

The proposed optimization framework integrates the DTBO algorithm with the Backward/Forward Sweep (BFS) load-flow method and is implemented in MATLAB.

## Objectives

- Minimize active power losses in radial distribution networks.
- Improve the voltage profile and maintain bus voltages within permissible limits.
- Determine the optimal locations and sizes of DG units.
- Determine the optimal locations and sizes of capacitor banks.
- Evaluate the effectiveness of coordinated DG and capacitor allocation.

## Methodology

1. Develop the radial distribution network model.
2. Perform base-case load-flow analysis using the Backward/Forward Sweep method.
3. Formulate the optimization problem considering power losses, voltage constraints, and DG/capacitor limits.
4. Apply the Driving Training-Based Optimization (DTBO) algorithm to determine optimal locations and sizes.
5. Perform load-flow analysis under different compensation scenarios.
6. Compare the results and evaluate the performance of the proposed approach.

## Test System

The proposed methodology is evaluated using a practical **78-bus, 11-kV radial distribution feeder** associated with the NEA Janakpur Distribution Center, Dhanusha, Nepal.

## Simulation Results

The optimization framework is evaluated under four operating scenarios:

| Scenario | Active Power Loss (kW) |
|---|---:|
| Base Case | 3995.96 |
| Capacitor Only | 1813.40 |
| DG Only | 839.46 |
| DG + Capacitor | 118.33 |

### Key Findings

- Combined DG and capacitor allocation achieves the lowest active power loss.
- Active power loss is reduced by approximately **97.04%** compared with the base case.
- Minimum bus voltage improves from 0.5481 p.u. to 0.9542 p.u.
- Coordinated DG and capacitor allocation provides better network performance than individual compensation scenarios.

## Technologies Used

- MATLAB
- Backward/Forward Sweep Load Flow
- Driving Training-Based Optimization (DTBO)
- Radial Distribution Network Analysis
- Metaheuristic Optimization

## Applications

- Distribution network planning and optimization.
- Distributed generation integration.
- Capacitor bank allocation.
- Power loss reduction.
- Voltage profile improvement.
- Distribution system performance enhancement.

## Collaborative Research Work

This project is a collaborative research work carried out by **Er. Om Prakash Jaiswal** and **Er. Saroj Kumar Sah (level 7), Nepal Electricity Authority (NEA), Janakpur Distribution Center (DCS)**, as part of the thesis research work.

The collaboration focuses on the optimal integration of Distributed Generation (DG) units and capacitor banks in radial distribution networks to improve voltage profiles and minimize power losses.

## Contributors

- **Er. Om Prakash Jaiswal**
  
  Department of Electrical Engineering  
  Institute of Engineering, Purwanchal Campus  
  Tribhuvan University, Nepal
- **Er. Saroj Kumar Sah**

  Nepal Electricity Authority (NEA), Janakpur Distribution Center (DCS)


## Conference Paper

**Title:** Optimal Sizing and Placement of DG and Capacitor in Radial Distribution Network Using Driving Training-Based Optimization (DTBO).

## Keywords

Distributed Generation, Capacitor Placement, DTBO, Radial Distribution Network, Power Loss Minimization, Voltage Profile Improvement, MATLAB.
