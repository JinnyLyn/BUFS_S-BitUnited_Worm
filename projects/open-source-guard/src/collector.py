import requests
import pandas as pd
import os
from dotenv import load_dotenv
import time

# .env 파일 로드
load_dotenv()
TOKEN = os.getenv("GITHUB_TOKEN")
HEADERS = {"Authorization": f"token {TOKEN}"}


def fetch_commits(owner, repo, pages=5):
    print(
        f"[*] '{owner}/{repo}'의 상세 코드(Diff) 데이터를 수집 중입니다... (속도가 느릴 수 있음)"
    )

    commits_data = []

    # API 제한 고려: 너무 많이 긁으면 차단되므로, 최근 30개 정도만 깊게 파봅니다.
    # (실제 서비스에선 더 많이 긁어야 함)
    MAX_COMMITS = 30
    count = 0

    for page in range(1, pages + 1):
        url = f"https://api.github.com/repos/{owner}/{repo}/commits?page={page}&per_page=10"
        response = requests.get(url, headers=HEADERS)

        if response.status_code != 200:
            print(f"[!] 목록 조회 실패: {response.status_code}")
            break

        commits_list = response.json()
        if not commits_list:
            break

        for summary in commits_list:
            if count >= MAX_COMMITS:
                break

            try:
                # 1. 커밋의 상세 주소(url)로 다시 요청을 보내야 'files'(Diff)가 나옵니다.
                detail_url = summary["url"]
                detail_res = requests.get(detail_url, headers=HEADERS)

                if detail_res.status_code != 200:
                    continue

                detail = detail_res.json()

                # 2. 변경된 파일들의 코드 조각(patch) 합치기
                code_diffs = []
                if "files" in detail:
                    for file in detail["files"]:
                        # patch가 있는 경우만 (바이너리 파일 등은 patch가 없음)
                        if "patch" in file:
                            code_diffs.append(file["patch"])

                # 코드가 너무 길면 CodeBERT가 힘들어하니 적당히 자름 (앞부분 1000자)
                full_code = "\n".join(code_diffs)[:1000]

                commit_info = {
                    "author_name": detail["commit"]["author"]["name"],
                    "date": detail["commit"]["author"]["date"],
                    "message": detail["commit"]["message"],
                    "sha": detail["sha"],
                    "code_diff": full_code,  # 여기가 핵심! 실제 코드가 들어감
                }
                commits_data.append(commit_info)
                count += 1
                print(f" -> [{count}/{MAX_COMMITS}] {detail['sha'][:7]} 코드 수집 완료")

            except Exception as e:
                print(f"[!] 파싱 에러: {e}")
                continue

            time.sleep(0.5)  # API 호출 제한 방지

        if count >= MAX_COMMITS:
            break
    return pd.DataFrame(commits_data)
