import numpy as np
import matplotlib.pyplot as plt

X_original = np.array([20,22,25,27,30,32,35])
y = np.array([50,55,65,70,80,85,90])

x_mean = np.mean(X_original)
x_std = np.std(X_original)
X = (X_original - x_mean) / x_std
m = 0
b = 0

learning_rate = 0.01
iterations = 1000
n = len(X)

cost_history = []
for i in range(iterations):
    y_pred = m * X + b

    cost = (1/(2*n)) * np.sum((y_pred - y)**2)
    cost_history.append(cost)

    dm = (1/n) * np.sum((y_pred - y) * X)
    db = (1/n) * np.sum(y_pred - y)

    m -= learning_rate * dm
    b -= learning_rate * db

print(f"RESULT: m = {m:.2f}, b = {b:.2f}")

plt.figure(figsize=(12, 4))
plt.subplot(1, 2, 1)
plt.scatter(X_original, y, color='blue') 
plt.plot(X_original, m * X + b, color='red')
plt.xlabel('Temperature (Celcius)')
plt.ylabel('Saels of Lemonade')
plt.title('Prediction of Lemonade Sales')
plt.legend()

plt.subplot(1, 2, 2)
plt.plot(cost_history)
plt.xlabel('Iteration')
plt.ylabel('Cost')
plt.title('Cost History')

plt.tight_layout()
plt.show()
