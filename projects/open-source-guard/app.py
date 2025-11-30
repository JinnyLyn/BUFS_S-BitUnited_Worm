import requests as r
import pandas as pd
import numpy as np
from sklearn.ensemble import IsolationForest
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score
import matplotlib.pyplot as plt

# Choose a repo
REPO_OWNER = 'python'
REPO_NAME = 'cpython'

# Fetch contributors using GitHub API
contributors_url = f'https://api.github.com/repos/{REPO_OWNER}/{REPO_NAME}/contributors'
contributors = r.get(contributors_url).json()

data = []
for user in contributors[:100]: # Up to top 100 contributors
    username = user['login']
    commits = user['contributions']

    user_data = r.get(f"https://api.github.com/users/{username}").json()
    followers = user_data.get('followers', 0)
    public_repos = user_data.get('public_repos', 0)
    following = user_data.get('following', 0)

    # Vector representation
    data.append([commits, followers, public_repos, following])
    
# DataFrame creation
df = pd.DataFrame(data, columns=["commits", "followers", "public_repos", "following"])

# Data preprocessing
# Some are injected for sus behavior sample (training purpose)
labels = np.ones(len(df))
anomaly_indices = np.random.choice(len(df), size=int(0.15 * len(df)), replace=False)
labels[anomaly_indices] = -1
df["label"] = labels

# Train-test split
X_train, X_test, y_train, y_test = train_test_split(
        df[["commits", "followers", "public_repos", "following"]],
        df["label"],
        test_size=0.3,
        random_state=42
        )

# Model training
model = IsolationForest(contamination=0.15, random_state=42)
model.fit(X_train)

# Predictions
preds = model.predict(X_test)
# 1 = normal, -1 = anomaly

# Evaluation
acc = accuracy_score(y_test, preds)
print(f"Model Accuracy: {acc * 100:.2f}%")

# Merging results and visualization
df_test = X_test.copy()
df_test["true_label"] = y_test
df_test["predicted"] = preds

plt.scatter(df_test["commits"], df_test["followers"], c(df_test["predicted"] == -1), cmap='coolwarm')
plt.title("Contributor Anomaly Detection")
plt.xlabel("Commits")
plt.ylabel("Followers")
plt.show()

# Newcomer test
new_user = np.array([[5, 2, 1, 0]])  # Example: 5 commits, 2 followers, 1 public repo, 0 following
prediction = model.predict(new_user)
print("New user:", "Normal" if prediction[0] == 1 else "Anomalous")

if prediction[0] == -1:
    print("Panik: CTA sent, production halted!")

