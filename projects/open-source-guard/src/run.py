import os
import collector
import detector_time
import detector_style
import detector_code
import main


def get_input(prompt, default_value):
    """takes input, returns default if user only hits enter"""
    user_input = input(f"{prompt} [Default: {default_value}]: ").strip()
    return user_input if user_input else default_value


def main_process():
    print("=" * 50)
    print("   Open Source Guard - Interactive Launcher")
    print("=" * 50)

    # Set Directory
    BASE_DIR = os.getcwd()
    DATA_DIR = os.path.join(BASE_DIR, "data")
    if not os.path.exists(DATA_DIR):
        os.makedirs(DATA_DIR)

    SAVE_PATH = os.path.join(DATA_DIR, "commits.csv")
    MODEL_TIME = os.path.join(BASE_DIR, "model_time.pkl")
    MODEL_STYLE = os.path.join(BASE_DIR, "model_style.pkl")
    MODEL_MATRIX = os.path.join(BASE_DIR, "model_style_matrix.pkl")

    # 1. Get config input
    repo_input = get_input("Target Repository (owner/repo)", "fail2ban/fail2ban")
    author_input = get_input("Target Author (GitHub Username)", "sebres")
    threshold_input = float(get_input("Security Threshold (0.1 ~ 1.0)", "0.4"))

    owner, repo = repo_input.split("/")

    # 2. Fetch data
    print(f"\n[Step 1] '{repo_input}' 데이터 수집 시작...")
    # collector.py의 fetch_commits 함수 호출
    df = collector.fetch_commits(owner, repo, pages=5)

    # Save Data
    df.to_csv(SAVE_PATH, index=False)
    print(f"[*] 데이터 저장 완료: {SAVE_PATH}")

    # 3. Train model
    print(f"\n[Step 2] 모델 학습 및 저장...")
    detector_time.train_and_detect_time_anomalies(
        SAVE_PATH, target_author=author_input, model_save_path=MODEL_TIME
    )

    detector_style.train_and_detect_style(
        SAVE_PATH,
        target_author=author_input,
        model_save_path=MODEL_STYLE,
        matrix_save_path=MODEL_MATRIX,
    )

    MODEL_CODE = os.path.join(BASE_DIR, "model_code.pkl")
    print(f"\n[Step 2.5] CodeBERT 기반 코드 스타일 학습...")
    detector_code.train_and_detect_code(
        SAVE_PATH, target_author=author_input, model_save_path=MODEL_CODE
    )

    # 4. Run the engine
    print(f"\n[Step 3] 보안 엔진 가동")
    main.run_security_engine(
        threshold=threshold_input,
        model_time_path=MODEL_TIME,
        model_style_path=MODEL_STYLE,
        matrix_path=MODEL_MATRIX,
        model_code_path=MODEL_CODE,
    )


if __name__ == "__main__":
    main_process()
