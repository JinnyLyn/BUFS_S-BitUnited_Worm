import pandas as pd
import torch
import joblib
import numpy as np
from torch._C import device
from transformers import RobertaTokenizer, RobertaModel
from transformers import logging as hf_logging
from sklearn.svm import OneClassSVM
import os

hf_logging.set_verbosity_error()


def get_code_embedding(text, tokenizer, model, device):
    """
    CodeBERT를 이용해 코드 텍스트를 벡터로 변환하는 함수
    """
    if not isinstance(text, str) or len(text.strip()) == 0:
        return np.zeros((768,))

    # 1. Tokenize
    inputs = tokenizer(text, return_tensors="pt", truncation=True, max_length=512)
    # 2. Move data to GPU
    inputs = {key: val.to(device) for key, val in inputs.items()}
    # 3. Pass model
    with torch.no_grad():
        outputs = model(**inputs)
    # 4. Extract embedding
    embedding = outputs.last_hidden_state[:, 0, :].cpu().numpy().flatten()
    return embedding


def train_and_detect_code(
    file_path, target_author=None, model_save_path="model_code.pkl"
):
    # CUDA(GPU) 사용 설정
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"\n[*] 사용 디바이스: {device}")

    print("[*] CodeBERT 모델 로딩 중...")
    tokenizer = RobertaTokenizer.from_pretrained("microsoft/codebert-base")
    model = RobertaModel.from_pretrained("microsoft/codebert-base")

    # Migrate model to GPU
    model.to(device)

    print("[*] 데이터 로딩 및 임베딩 추출 시작")
    df = pd.read_csv(file_path)

    # code_diff 없을 시 예외처리
    if "code_diff" not in df.columns:
        print("[!] ERROR: 데이터에 'code_diff' 컬럼이 없습니다.")
        print("collector.py 업데이트 후 데이터를 다시 수집하세요")
        return

    if target_author is None:
        target_author = df["author_name"].mode()[0]

    target_df = df[df["author_name"] == target_author].copy()

    # 벡터 변환 (GPU 가속)
    embeddings = []
    total = len(target_df)

    print(f"[*] 총 {total}개의 코드 조각을 분석합니다...")

    for i, code in enumerate(target_df["code_diff"]):
        emb = get_code_embedding(code, tokenizer, model, device)
        embeddings.append(emb)
        if (i + 1) % 10 == 0:
            print(f" -> {i + 1}/{total} 처리 중...")

    X_train = np.array(embeddings)

    # One-Class SVM 학습 (이건 CPU가 빠름)
    print("[*] 패턴 학습 중 (One-Class SVM)...")
    clf = OneClassSVM(gamma="auto", nu=0.1)
    clf.fit(X_train)

    # 테스트 및 저장
    joblib.dump(clf, model_save_path)
    print(f"[*] 모델 저장 완료: {model_save_path}")

    return tokenizer, model
