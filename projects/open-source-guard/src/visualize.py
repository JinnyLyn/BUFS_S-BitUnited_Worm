import matplotlib.pyplot as plt
import pandas as pd
import joblib
import os
from datetime import datetime
from sklearn.metrics.pairwise import cosine_similarity

# 한글 폰트 설정 (깨짐 방지)
plt.rcParams['font.family'] = 'Malgun Gothic' # 윈도우용
plt.rcParams['axes.unicode_minus'] = False    # 마이너스 기호 깨짐 방지

def visualize_performance():
    print("[*] 결과 그래프 생성 중...")
    
    # 1. 모델 로드 (run.py가 만든 경로 기준)
    BASE_DIR = os.path.dirname(os.path.abspath(__file__)) # src 폴더
    PROJECT_DIR = os.path.dirname(BASE_DIR)               # 루트 폴더
    
    # 모델 파일 경로 (run.py에서 생성된 위치)
    try:
        model_time = joblib.load(os.path.join(PROJECT_DIR, "model_time.pkl"))
        vectorizer = joblib.load(os.path.join(PROJECT_DIR, "model_style.pkl"))
        tfidf_matrix = joblib.load(os.path.join(PROJECT_DIR, "model_style_matrix.pkl"))
    except FileNotFoundError:
        print("[!] 모델 파일이 없습니다. 먼저 run.py를 실행해 학습을 완료하세요.")
        return

    # 2. 테스트 데이터셋 (검증용 시나리오 4개)
    scenarios = [
        "Normal (정상)", 
        "Time Anomaly (시간이상)", 
        "Style Anomaly (스타일이상)", 
        "Attack (공격/둘다이상)"
    ]
    
    test_cases = [
        ("2025-11-28T21:00:00Z", "Updated filter regex for apache"), # 정상
        ("2025-11-29T04:00:00Z", "Fixed typo in jail configuration"), # 시간 이상
        ("2025-11-28T20:00:00Z", "Add online casino game integration"), # 스타일 이상
        ("2025-11-29T04:00:00Z", "Upload malware binary to server")   # 공격
    ]


    time_scores = []
    style_scores = []

    # 3. 점수 계산
    for date_str, msg in test_cases:
        # 시간 점수
        dt = datetime.strptime(date_str, "%Y-%m-%dT%H:%M:%SZ")
        t_score = model_time.decision_function([[dt.hour, dt.weekday()]])[0]
        time_scores.append(t_score)

        # 스타일 점수
        msg_vec = vectorizer.transform([msg])
        s_score = cosine_similarity(msg_vec, tfidf_matrix).max()
        style_scores.append(s_score)

    # 4. 그래프 그리기 (2개의 서브플롯)
    fig, ax = plt.subplots(1, 2, figsize=(12, 5))
    
    # 색상 설정 (파랑: 안전, 빨강: 위험)
    colors = ['blue', 'red', 'red', 'red'] # 시나리오별 색상

    # (1) 시간 이상 탐지 그래프
    ax[0].bar(scenarios, time_scores, color=['blue', 'red', 'blue', 'red'], alpha=0.7)
    ax[0].axhline(y=0, color='black', linestyle='--', linewidth=2, label='Threshold (0.0)')
    ax[0].set_title("Time Anomaly Score (시간 패턴)", fontsize=14)
    ax[0].set_ylabel("Anomaly Score (음수면 이상)", fontsize=12)
    ax[0].legend()
    ax[0].grid(axis='y', linestyle='--', alpha=0.5)

    # (2) 스타일 유사도 그래프
    ax[1].bar(scenarios, style_scores, color=['blue', 'blue', 'red', 'red'], alpha=0.7)
    ax[1].axhline(y=0.4, color='black', linestyle='--', linewidth=2, label='Threshold (0.4)')
    ax[1].set_title("Linguistic Style Similarity (언어 스타일)", fontsize=14)
    ax[1].set_ylabel("Similarity Score (낮으면 이상)", fontsize=12)
    ax[1].set_ylim(0, 1.0) # 0~1 사이로 고정
    ax[1].legend()
    ax[1].grid(axis='y', linestyle='--', alpha=0.5)

    plt.tight_layout()
    
    # 이미지 저장
    save_path = os.path.join(PROJECT_DIR, "result_graph.png")
    plt.savefig(save_path)
    print(f"[*] 그래프 저장 완료: {save_path}")
    plt.show()

if __name__ == "__main__":
    visualize_performance()
