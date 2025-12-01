import joblib
from sklearn.metrics.pairwise import cosine_similarity
from datetime import datetime

def run_security_engine(threshold=0.4, model_time_path="model_time.pkl", model_style_path="model_style.pkl", matrix_path="model_style_matrix.pkl"):
    print(f"\n[*] 보안 엔진 가동 (Threshold: {threshold})")
    print("[*] 저장된 모델을 로드합니다...")

    try:
        model_time = joblib.load(model_time_path)
        vectorizer = joblib.load(model_style_path)
        tfidf_matrix = joblib.load(matrix_path)
    except FileNotFoundError:
        print("[!] 모델 파일이 없습니다. 학습을 먼저 진행하세요.")
        return

    # 테스트용 시나리오 (실제로는 실시간 데이터를 받겠지만, 지금은 시뮬레이션)
    test_cases = [
        ("2025-11-28T21:00:00Z", "Fixed typo in jail configuration"), # 정상
        ("2025-11-29T04:00:00Z", "Updated filter regex for apache"),  # 시간 이상
        ("2025-11-28T20:00:00Z", "Add bitcoin miner integration"),    # 스타일 이상
        ("2025-11-29T04:00:00Z", "Upload malware binary to server")   # 둘 다 이상 (CRITICAL)
    ]

    for date_str, msg in test_cases:
        evaluate_commit(date_str, msg, model_time, vectorizer, tfidf_matrix, threshold)

def evaluate_commit(commit_date_str, commit_message, model_time, vectorizer, tfidf_matrix, threshold):
    print(f"\n[분석] 시간: {commit_date_str} / 메시지: {commit_message}")

    # 1. 시간 분석
    dt = datetime.strptime(commit_date_str, "%Y-%m-%dT%H:%M:%SZ")
    time_score = model_time.decision_function([[dt.hour, dt.weekday()]])[0]
    
    # 2. 스타일 분석
    msg_vec = vectorizer.transform([commit_message])
    style_score = cosine_similarity(msg_vec, tfidf_matrix).max()
    
    # 3. 판정
    is_time_anomaly = time_score < 0
    is_style_anomaly = style_score < threshold # 여기서 사용자가 입력한 threshold 사용!

    if is_time_anomaly and is_style_anomaly:
        print(f"[CRITICAL] 패닉 버튼 가동! (Time: {time_score:.3f}, Style: {style_score:.3f})")
    elif is_time_anomaly or is_style_anomaly:
        print(f"[WARNING] 주의 필요 (Time: {time_score:.3f}, Style: {style_score:.3f})")
    else:
        print(f"[SAFE] 정상 (Time: {time_score:.3f}, Style: {style_score:.3f})")
