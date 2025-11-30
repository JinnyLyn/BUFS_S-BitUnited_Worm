import pandas as pd
import numpy as np
from sklearn.ensemble import IsolationForest
import matplotlib.pyplot as plt
import joblib

def train_and_detect_time_anomalies(file_path, target_author=None, contamination=0.01):
    # 1. 데이터 불러오기
    print("[*] 데이터 로딩 중...")
    df = pd.read_csv(file_path)
    
    # 날짜 문자열을 파이썬 날짜 객체로 변환 (UTC 기준)
    df['date'] = pd.to_datetime(df['date'])
    
    # 2. 특정 작성자 필터링 (Target Profiling)
    # sebres와 같이 데이터가 많은 사람 1명을 타겟으로 잡아야 정확도가 높습니다.
    # target_author가 없으면 가장 많이 등장한 사람을 자동으로 선택합니다.
    if target_author is None:
        target_author = df['author_name'].mode()[0]
        
    print(f"[*] 분석 대상(Target Profile): '{target_author}'")
    
    # 해당 작성자의 데이터만 추출
    target_df = df[df['author_name'] == target_author].copy()
    
    if len(target_df) < 10:
        print("[!] 경고: 데이터가 너무 적어서 정확한 학습이 어렵습니다.")

    # 3. Feature Engineering (핵심: 문자를 숫자로)
    # - hour: 0~23 (시간대 패턴)
    # - weekday: 0~6 (요일 패턴, 0=월요일)
    target_df['hour'] = target_df['date'].dt.hour
    target_df['weekday'] = target_df['date'].dt.weekday
    
    # 학습에 사용할 데이터 (X) 준비
    # 우리는 '시간'과 '요일' 두 가지 특징만 봅니다.
    X_train = target_df[['hour', 'weekday']]
    
    print(f"[*] 학습 데이터 크기: {len(X_train)}개")

    # 4. 모델 학습 (Isolation Forest)
    # - contamination: 전체 데이터 중 이상치(Outlier)가 섞여있을 확률 (보통 0.01~0.05로 잡음)
    # - random_state: 실행할 때마다 결과가 똑같게 고정
    model = IsolationForest(n_estimators=100, contamination=contamination, random_state=42)
    model.fit(X_train.values)
    
    print("[*] 모델 학습 완료! 정상 패턴을 학습했습니다.")
    
    # ---------------------------------------------------------
    # 5. 테스트: AI가 공격자를 잡을 수 있을까?
    # ---------------------------------------------------------
    
    # 시나리오 1: 평소 패턴 (저녁 9시 화요일) -> 정상이어야 함
    normal_test = [[21, 1]] 
    
    # 시나리오 2: 이상 패턴 (새벽 4시 일요일) -> 공격(이상징후)으로 잡아야 함
    # *참고: 만약 target_author가 원래 새벽에 일하는 사람이면 이게 '정상'으로 뜰 겁니다.
    attack_test = [[4, 6]] 
    
    # 예측 (-1은 이상징후, 1은 정상)
    pred_normal = model.predict(normal_test)
    pred_attack = model.predict(attack_test)
    
    # 점수 (점수가 낮을수록, 즉 음수일수록 더 강력한 이상징후)
    score_normal = model.decision_function(normal_test)
    score_attack = model.decision_function(attack_test)

    print("\n" + "="*45)
    print("       [시간대 이상탐지 결과]")
    print("="*45)
    
    print(f"1. 정상 데이터 테스트 (21시, 화요일):")
    print(f"   -> 예측: {'[!] 정상' if pred_normal[0] == 1 else '[!] 이상징후'}")
    print(f"   -> 점수: {score_normal[0]:.4f} (양수면 안전)")
    
    print(f"\n2. 공격 시뮬레이션 (04시, 일요일):")
    print(f"   -> 예측: {'[!] 정상' if pred_attack[0] == 1 else '[!] 이상징후'}")
    print(f"   -> 점수: {score_attack[0]:.4f} (음수면 위험!)")
    
    print("="*45)
    
    # 모델 저장 (나중에 쓰기 위해)
    joblib.dump(model, "../model_time.pkl")
    print("[*] 모델이 '../model_time.pkl'로 저장되었습니다.")
