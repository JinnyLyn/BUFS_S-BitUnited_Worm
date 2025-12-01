import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
import joblib

def train_and_detect_style(file_path, target_author=None, model_save_path="model_style.pkl", matrix_save_path="model_style_matrix.pkl"):
    # load data
    df = pd.read_csv(file_path)

    # Set target author
    if target_author is None:
        target_author = df['author_name'].mode()[0]

    print(f"[*] 스타일 분석 대상: '{target_author}'")

    # fetches the author's commit messages
    # NaN will be filled with empty string to prevent errors
    author_messages = df[df['author_name'] == target_author]['message'].fillna("")
    print(f"[*] 학습할 메시지 수: {len(author_messages)}개")

    # AI training (TF-IDF Vectorizer)
    # max_features=1000 가장 자주 쓰이는 단어 1000개만 본다 (잡음제거)
    # stop_words='english': 'the', 'a', 'is' 같은 의미 없는 영단어는 무시
    vectorizer = TfidfVectorizer(max_features=1000, stop_words='english')
    # 작성자의 모든 메시지 학습 후 '단어 사전'과 '패턴'을 익힘
    tfidf_matrix = vectorizer.fit_transform(author_messages)

    print("[*] 스타일학습 완료")

    # ------------------------------------
    # TEST: "이 사람이 쓴 글이 맞는가?"
    # ------------------------------------

    # scenario 1: 평소 이 사람이 자주 쓰는 스타일 (버그 수정, 업뎃 등)
    normal_text = "Fixed typo"

    # scenario 2: 남이 남길법한 메시지 또는 평소 프로젝트와 상관없는 단어들
    anomaly_text = "Upload binary for payment gateway integration"

    # 테스트 메시지를 벡터(숫자)로 변환
    normal_vec = vectorizer.transform([normal_text])
    anomaly_vec = vectorizer.transform([anomaly_text])

    # 유사도 측정 (Cosine Similarity)
    # 1.0에 가까울수록 완전 똑같은 스타일, 0에 가까울수록 듣도보도 못한 소리
    score_normal = cosine_similarity(normal_vec, tfidf_matrix).max()
    score_anomaly = cosine_similarity(anomaly_vec, tfidf_matrix).max()

    # 임계값(Threshold): 이 점수보다 낮으면 의심
    # 보통 0.1~0,2 밑이면 딴소리
    THRESHOLD = 0.2

    print("\n"+"="*45)
    print("       [언어 스타일 분석 결과]")
    print("="*45)

    print(f"1. 정상 메시지 예시: '{normal_text}'")
    print(f"   -> 유사도 점수: {score_normal:.4f}")
    print(f"   -> 판정: {'본인 맞음' if score_normal > THRESHOLD else '스타일 불일치'}")
    
    print(f"\n2. 이상 메시지 예시: '{anomaly_text}'")
    print(f"   -> 유사도 점수: {score_anomaly:.4f}")
    print(f"   -> 판정: {'본인 맞음' if score_anomaly > THRESHOLD else '스타일 불일치'}")

    print("="*45)

    # Save model for later purposes
    joblib.dump(vectorizer, model_save_path)
    joblib.dump(tfidf_matrix, matrix_save_path)
    print("[*] 스타일 모델 저장 완료")

