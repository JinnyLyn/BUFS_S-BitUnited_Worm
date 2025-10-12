#!/usr/bin/python3

import numpy as np
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression
from sklearn.metrics import r2_score
 # 기온 데이터 (독립변수)
X = np.array([20,22,25,27,30,32,35]).reshape(-1,1)
 # 레모네이드 판매량 데이터 (종속변수)
y = np.array([50,55,65,70,80,85,90])
 # 선형회귀 모델 생성 및 학습
model = LinearRegression()
model.fit(X, y)
 # 예측
X_test = np.array([23,28,33]).reshape(-1,1)
y_pred = model.predict(X_test)
 # 결과 출력
print(f"gradient: {model.coef_[0]:.2f}")
print(f"y Intercept: {model.intercept_:.2f}")
print(f"R-squared: {r2_score(y, model.predict(X)):.2f}")
print(f"Sales Prediction: {y_pred}")
 # 시각화
plt.scatter(X, y, color='blue', label='actual data')
plt.plot(X, model.predict(X), color='red', label='regression line')
plt.scatter(X_test, y_pred, color='green', label='Predicted Data')
plt.xlabel('Temperature (°C)')
plt.ylabel('Lemonade Sales')
plt.title('Linear regression of temperature and lemonade sales')
plt.legend()
plt.show()
