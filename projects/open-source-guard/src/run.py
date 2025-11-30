import os
import pandas as pd
import collector
import detector_time
import detector_style
import main

def get_input(prompt, default_value):
    """takes input, returns default if user only hits enter"""
    user_input = input(f"{prompt} [Default: {default_value}]: ").strip()
    return user_input if user_input else default_value

def main_process():
    print("="*50)
    print("   Open Source Guard - Interactive Launcher")
    print("="*50)

    # 1. 설정 입력 받기
    repo_input = get_input("Target Repository (owner/repo)", "fail2ban/fail2ban")
    author_input = get_input("Target Author (GitHub Username)", "sebres")
    threshold_input = float(get_input("Security Threshold (0.1 ~ 1.0)", "0.4"))
    
    owner, repo = repo_input.split('/')

    # 2. 데이터 수집 단계
    print(f"\n[Step 1] '{repo_input}' 데이터 수집 시작...")
    # collector.py의 fetch_commits 함수 호출
    df = collector.fetch_commits(owner, repo, pages=5)
    
    # 데이터 저장
    if not os.path.exists("../data"):
        os.makedirs("../data")
    save_path = "../data/commits.csv"
    df.to_csv(save_path, index=False)
    print(f"[*] 데이터 저장 완료: {save_path}")

    # 3. 모델 학습 단계
    print(f"\n[Step 2] '{author_input}' 프로파일링 및 모델 학습...")
    
    # 시간 분석기 학습
    detector_time.train_and_detect_time_anomalies(save_path, target_author=author_input)
    
    # 스타일 분석기 학습
    detector_style.train_and_detect_style(save_path, target_author=author_input)

    # 4. 보안 엔진 가동 (시뮬레이션)
    print(f"\n[Step 3] 보안 엔진 가동 (Threshold: {threshold_input})...")
    main.run_security_engine(threshold=threshold_input)

if __name__ == "__main__":
    main_process()
