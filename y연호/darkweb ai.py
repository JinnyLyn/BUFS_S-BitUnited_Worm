
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!
# !!!!! 알림: 다크웹 접속은 법적 문제가 생길 수 있늠 해당 국가 법률 사항 준수 전엔 사용을 절대 금함 !!!!!

# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!
# !!!!! 알림: 해당 ai는 보안상 안전하지 않음 더욱 안전한 개발이 있기 전까지 net접속을 절대 금함 !!!!!


#추가하고 싶은 기능

#텔레그램으로 알림 오게
#클라우드 연동,저장
#음성입력 출력으로 대화가 가능하게 #하드웨어도 같이 건드려야함 집안에 카메라가 달린 기기 소유시 정보보안에 더욱 주의

import requests
import socks
import socket
from bs4 import BeautifulSoup
import openai
import re
import time

# OpenAI API 키 설정
openai.api_key = "MY_OPENAI_API_KEY"  #실제 사용시 본인 키로 바꿀 것

# Tor 프록시 설정
socks.set_default_proxy(socks.SOCKS5, "127.0.0.1", 9050) #기본 포트이니 특이사항 없으면 건들지 말 것
socket.socket = socks.socksocket

#found and ask to gpt functions
def fetch_darkweb_html(url): #Tor로 다크웹 사이트 HTML 가져오기
    try:
        headers = {"User-Agent": "Mozilla/5.0"}
        response = requests.get(url, headers=headers, timeout=20)
        if response.status_code == 200:
            print(f"[+] 접속 성공: {url}")
            return response.text
        else:
            print(f"[!] 오류 ({response.status_code}): {url}")
            return None
    except Exception as e:
        print(f"[!] 접속 실패: {url} / 이유: {e}")
        return None

def extract_relevant_posts(html): #게시글 중 관심 키워드 포함된 것만 추출
    soup = BeautifulSoup(html, "html.parser")
    posts = []

    for tag in soup.find_all(["p", "div", "span"]):
        text = tag.get_text().strip()
        if any(k in text.lower() for k in ["exploit", "cve", "0day", "bypass"]):
            posts.append(text)
    return posts

def summarize_with_gpt(text): #GPT-4로 게시글 요약
    try:
        response = openai.ChatCompletion.create(
            model="gpt-4",
            messages=[
                {"role": "system", "content": "사이버 보안을 공부중인데 새로 나온 공격,방어법이야 읽고 원리를 자세히 키워드를 넣어서 설명해줘."},
                {"role": "user", "content": f"요약 대상 게시글:\n{text}"}
            ]
        )
        return response.choices[0].message.content.strip()
    except Exception as e:
        return f"[GPT 요약 실패]: {e}"

def check_public_ip(): #현재 공용 IP 확인
    try:
        r = requests.get("http://httpbin.org/ip", timeout=10)
        return r.json().get("origin")
    except:
        return "확인 실패"

def is_using_tor(): #Tor 네트워크 경유 여부 확인
    try:
        r = requests.get("https://check.torproject.org/", timeout=10)
        return "Congratulations" in r.text
    except:
        return False

def analyze_risks(html): #HTML 내 위험요소 탐색
    risks = []
    if "<script" in html.lower():
        risks.append("⚠️ JavaScript 포함됨")
    if "<iframe" in html.lower():
        risks.append("⚠️ iframe 포함됨")
    if re.search(r"\.exe|\.zip|\.scr|\.bat", html.lower()):
        risks.append("⚠️ 실행파일 링크 포함됨")
    return risks

def prompt_user(ip, tor, risks, url): #위험 알리고 사용자에게 접속 동의 받기
    print(f"\n[🕵️ IP]: {ip}")
    print(f"[🌐 Tor 사용 중]: {'✅' if tor else '❌'}")
    if risks:
        print(f"[위험요소 탐지 - {url}]:")
        for r in risks:
            print(" -", r)
    else:
        print("[특별한 위험요소 없음]")
    print("이 사이트에 접근할까요? (y/n)")
    return input("> ").strip().lower() == "y"

def main(): #전체 프로그램 흐름 제어
    ip = check_public_ip()
    tor = is_using_tor()

    try:
        with open("onion_sites.txt", "r") as f:
            sites = [line.strip() for line in f if line.strip()]
    except:
        print("onion_sites.txt 파일을 찾을 수 없습니다.")
        return

    for url in sites:
        print(f"\n=== [분석 대상] {url} ===")

        html = fetch_darkweb_html(url)
        if not html:
            continue

        risks = analyze_risks(html)
        if not prompt_user(ip, tor, risks, url):
            print("사용자 거부 → 사이트 건너뜀")
            continue

        posts = extract_relevant_posts(html)
        if not posts:
            print("[-] 관련 게시글 없음.")
            continue

        print(f"[+] 관련 게시글 {len(posts)}개 발견됨")

        for i, post in enumerate(posts[:3]):  # 최대 3개만 출력
            print(f"\n 게시글 {i + 1}:\n{post}")
            summary = summarize_with_gpt(post)
            print(f"GPT 요약:\n{summary}")
            print("-" * 60)

        time.sleep(3)  # 다음 사이트 분석 전 잠깐 대기

if __name__ == "__main__":
    main()