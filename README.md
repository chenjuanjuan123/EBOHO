# EBOHO Algorithm

## Overview
**EBOHO (Enhanced Hippopotamus Optimization)** is an improved version of the Hippopotamus Optimization (HO) algorithm. The improvements include:
1. **Beta Function Initialization**: The population is initialized using the Beta distribution, which enhances the diversity and coverage of the search space during the early stages of optimization.
2. **Elite-Mean Operator**: This operator combines the global best solution with the mean of the population to improve convergence speed and balance exploration and exploitation.
3. **Lens Imaging Reverse Learning**: This strategy dynamically adjusts the center of the search space and generates reverse candidate solutions to avoid local optima and enhance global search.

## Requirements
- **MATLAB** (Version 2024 or higher recommended)
- **Git** for version control (if you plan to clone the repository)

## Performance and Experimentation
The **EBOHO** algorithm has been tested on various benchmark functions, including **CEC2017** and others. All experiments were conducted using the **Optimization Algorithm App v6.0**, available through our WeChat public account **Get a code**.

For detailed performance analysis, refer to the platform where you can experiment with different algorithms and benchmark functions.

- **WeChat Public Account**: Get a code
- **App Version**: 6.0 (Optimization Algorithm Testing Platform)

## Termination Condition Note:
The provided code uses **iteration count** as the termination condition for the algorithm. However, when comparing the performance of different algorithms, it is recommended to use **function evaluations** as the termination condition for a more accurate performance comparison. To implement this, simply add a counter inside the algorithm to increment the evaluation count (i.e., `evaluation_count = evaluation_count + 1`) every time a function evaluation is made. This adjustment ensures that the comparison of different algorithms is done based on a consistent evaluation budget, rather than the number of iterations alone.
