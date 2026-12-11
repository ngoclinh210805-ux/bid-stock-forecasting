# bid-stock-forecasting
# BID Stock Price Forecasting: ARIMA vs. Machine Learning
## Objective
Compare ARIMA, XGBoost and Random Forest in forecasting BID stock price.
## Data
2,745 daily trading observations (2015–2025).
## Methods
Data cleaning, winsorization, ADF test, ARIMA, XGBoost, Random Forest.
## Results
| Model | MAE |
|---|---|
| ARIMA | 4.84 |
| XGBoost | 0.86 |
| Random Forest | 0.28 |
## Tools
Python (Pandas, scikit-learn, XGBoost, statsmodels)
