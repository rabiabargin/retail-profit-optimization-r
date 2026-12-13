# Retail Pricing & Profit Optimization Analysis in R

## Project Overview
This project models and optimizes end-of-season discount strategies for a multi-category apparel retailer using **R (`dplyr`, `tidyr`, `ggplot2`)**. By simulating demand elasticity (sell-through rates) and unit margin erosion across discount tiers ranging from **0% to 60%** (in 5% increments), the analysis identifies the exact **profit-maximizing discount points** and **break-even thresholds** for six core product categories.

## Key Analytical Findings
1. **Two-Tier Optimal Discount Structure:**
   - **20% Optimal Tier:** *Dress* (`20,672 TRY`), *Jeans* (`20,520 TRY`), and *Sweater* (`19,200 TRY`) reach maximum campaign profitability at a **20% discount**.
   - **25% Optimal Tier:** Higher-margin items—*Coat* (`25,438 TRY`), *Shirt* (`18,910 TRY`), and *T-Shirt* (`18,000 TRY`)—maximize net profit at a **25% discount**.
2. **Break-Even & Loss Threshold (>50% Discount):**
   - Across all categories, discounts exceeding **50%** push unit contribution margins below zero, turning high sales volume into net financial losses.

## Visualization
![Retail Profit Optimization Curves](retail_profit_optimization.png)

## Marketing & Commercial Action Plan
- **Segmented Campaign Rollout:** Launch a dual-tier promotional structure (*"25% Off Coats & Tops | 20% Off Denim, Dresses & Knitwear"*) rather than a flat store-wide discount.
- **Cross-Sell Bundling ("Winter Combo"):** Pair a *Coat* (25% tier) with a *Sweater* (20% tier) at a **22.5% bundle discount** (`1,860 TRY` vs. `2,400 TRY` list price) to increase Average Order Value (AOV) while generating `690 TRY` net profit per bundle.
- **Pricing Governance Rule:** Enforce a strict **45% maximum discount cap** to prevent margin erosion during clearance events.

## Tech Stack
- **Language:** R (v4.6+)
- **Libraries:** `dplyr`, `tidyr`, `ggplot2`
