import requests
import pandas as pd
import os
from dotenv import load_dotenv
import time

# get token
load_dotenv()
TOKEN = os.getenv("GITHUB_TOKEN")
HEADERS = {"Authorization": f"token {TOKEN}"}

def fetch_commits(owner, repo, pages=5):
    """
    fetch specific repo.
    pages: pages to fetch (about 30 commits a page)
    """
    print(f"[*] '{owner}/{repo}'의 커밋 데이터를 수집 중입니다...")

    commits_data = []

    for page in range(1, pages + 1):
        url = f"https://api.github.com/repos/{owner}/{repo}/commits?page={page}&per_page=100"
        response = requests.get(url, headers=HEADERS)

        if response.status_code != 200:
            print(f"[!] Error: {response.status_code}")
            break

        commits = response.json()
        if not commits:
            break

        for commit in commits:
            try:
                commit_info = {
                    'author_name': commit['commit']['author']['name'],
                    'date': commit['commit']['author']['date'],
                    'message': commit['commit']['message'],
                    'sha': commit['sha']
                    # diff ignored bc of API limitations
                }
                commits_data.append(commit_info)
            except:
                continue


        print(f" -> {page}페이지 수집 완료 ({len(commits)}개)")
        time.sleep(1)

    return pd.DataFrame(commits_data)

