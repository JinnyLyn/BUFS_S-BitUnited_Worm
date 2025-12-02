import joblib
from sklearn.metrics.pairwise import cosine_similarity
from datetime import datetime
import os
import torch
import numpy as np

# detector_code의 임베딩 함수 재사용
from detector_code import get_code_embedding
from transformers import RobertaTokenizer, RobertaModel
from transformers import logging as hf_logging

hf_logging.set_verbosity_error()


def run_security_engine(
    threshold=0.4,
    model_time_path="model_time.pkl",
    model_style_path="model_style.pkl",
    matrix_path="model_style_matrix.pkl",
    model_code_path="model_code.pkl",
):
    print(f"\n[*] 보안 엔진 가동 (Threshold: {threshold})")

    # 디바이스 설정 (GPU)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    print("[*] 3대 보안 모델 로딩 중... (Time, Style, CodeBERT)")
    try:
        # 1. 시간 모델
        model_time = joblib.load(model_time_path)

        # 2. 스타일 모델
        vectorizer = joblib.load(model_style_path)
        tfidf_matrix = joblib.load(matrix_path)

        # 3. 코드 스타일 모델 (CodeBERT + SVM)
        clf_code = joblib.load(model_code_path)

        # CodeBERT 엔진 로드 (임베딩 추출용)
        print("[*] CodeBERT 엔진 예열 중...")
        tokenizer = RobertaTokenizer.from_pretrained("microsoft/codebert-base")
        bert_model = RobertaModel.from_pretrained("microsoft/codebert-base")
        bert_model.to(device)

    except FileNotFoundError as e:
        print(f"[!] 모델 파일 누락: {e}")
        return

    # 테스트 시나리오 (가상 데이터)
    # 실제로는 diff 코드가 들어와야 함
    test_cases = [
        # (시간, 메시지, 코드)
        (
            "2025-11-28T21:00:00Z",
            "Fixed typo in jail configuration",
            "if x == 1:\n    print('debug')",
        ),  # 정상
        (
            "2025-11-29T04:00:00Z",
            "Updated filter regex for apache",
            "import os\nos.system('rm -rf /')",
        ),  # 시간 이상 + 코드 이상(가정)
        (
            "2025-11-29T04:00:00Z",
            "Upload malware binary to server",
            "def cryptic_func():\n    eval(payload)",
        ),  # 3박자 모두 이상 (CRITICAL)
    ]

    for date_str, msg, code in test_cases:
        evaluate_commit(
            date_str,
            msg,
            code,
            model_time,
            vectorizer,
            tfidf_matrix,
            clf_code,
            tokenizer,
            bert_model,
            device,
            threshold,
        )


def evaluate_commit(
    date_str,
    msg,
    code,
    model_time,
    vectorizer,
    tfidf_matrix,
    clf_code,
    tokenizer,
    bert_model,
    device,
    threshold,
):
    print(f"\n[분석] 시간: {date_str} / 메시지: {msg[:30]}...")

    # --- 1. 시간 분석 ---
    dt = datetime.strptime(date_str, "%Y-%m-%dT%H:%M:%SZ")
    time_score = model_time.decision_function([[dt.hour, dt.weekday()]])[0]

    # --- 2. 언어 스타일 분석 ---
    msg_vec = vectorizer.transform([msg])
    style_score = cosine_similarity(msg_vec, tfidf_matrix).max()

    # --- 3. 코드 스타일 분석 (NEW!) ---
    # 입력된 코드를 벡터로 변환
    code_vec = get_code_embedding(code, tokenizer, bert_model, device)
    # SVM 판별 (양수면 정상, 음수면 이상)
    code_score = clf_code.decision_function([code_vec])[0]

    # --- 최종 판정 (Ensemble) ---
    is_time_anomaly = time_score < 0
    is_style_anomaly = style_score < threshold
    is_code_anomaly = code_score < 0

    # 위험 요소를 리스트로 관리
    risks = []
    if is_time_anomaly:
        risks.append("시간")
    if is_style_anomaly:
        risks.append("말투")
    if is_code_anomaly:
        risks.append("코드")

    risk_count = len(risks)

    print(
        f"   -> 점수 | Time: {time_score:.3f} | Style: {style_score:.3f} | Code: {code_score:.3f}"
    )

    if risk_count >= 2:  # 2개 이상 이상하면 차단
        print(f" [CRITICAL] 패닉 버튼 가동! (위험요소: {', '.join(risks)})")
    elif risk_count == 1:
        print(f" [WARNING] 주의 필요 (위험요소: {', '.join(risks)})")
    else:
        print(f" [SAFE] 정상적인 기여입니다.")
