import streamlit as st
import pandas as pd
import joblib
import os
import torch
import numpy as np
from datetime import datetime
import plotly.graph_objects as go
import plotly.figure_factory as ff
from transformers import RobertaTokenizer, RobertaModel, logging as hf_logging

# 로그 차단
hf_logging.set_verbosity_error()

st.set_page_config(page_title="Open Source Guard", layout="wide")

# ---------------------------------------------------------
# 1. 설정 및 모델/데이터 로딩
# ---------------------------------------------------------
@st.cache_resource
def load_resources():
    BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    DATA_PATH = os.path.join(BASE_DIR, "data", "commits.csv")
    
    paths = {
        "time": os.path.join(BASE_DIR, "model_time.pkl"),
        "style": os.path.join(BASE_DIR, "model_style.pkl"),
        "matrix": os.path.join(BASE_DIR, "model_style_matrix.pkl"),
        "code": os.path.join(BASE_DIR, "model_code.pkl"),
    }
    
    try:
        # 모델 로드
        models = {
            "time": joblib.load(paths["time"]),
            "vectorizer": joblib.load(paths["style"]),
            "matrix": joblib.load(paths["matrix"]),
            "clf_code": joblib.load(paths["code"]),
        }
        
        # 데이터 로드 (비교군 생성용)
        if os.path.exists(DATA_PATH):
            history_df = pd.read_csv(DATA_PATH)
            history_df['date'] = pd.to_datetime(history_df['date'])
        else:
            history_df = None

        # CodeBERT
        device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
        tokenizer = RobertaTokenizer.from_pretrained("microsoft/codebert-base")
        bert_model = RobertaModel.from_pretrained("microsoft/codebert-base")
        bert_model.to(device)
        
        return models, history_df, tokenizer, bert_model, device
        
    except Exception as e:
        st.error(f"시스템 로딩 실패: {e}")
        return None, None, None, None, None

# ---------------------------------------------------------
# 2. 메인 UI
# ---------------------------------------------------------
st.title("🛡️ Open Source Guard Control Center")
st.markdown("### 📊 기여자 행위 검증 및 정상 분포 비교")

# 사이드바
st.sidebar.header("Settings")
threshold = st.sidebar.slider("Style Threshold (민감도)", 0.0, 1.0, 0.4)

models, history_df, tokenizer, bert_model, device = load_resources()

if not models:
    st.stop()

# ---------------------------------------------------------
# 3. 정상 데이터(Baseline) 분포 계산
# ---------------------------------------------------------
# 과거 데이터들의 점수를 미리 계산해둡니다 (비교용)
if history_df is not None:
    # 1. 시간 점수 분포
    dates = history_df['date']
    time_features = [[d.hour, d.weekday()] for d in dates]
    baseline_time_scores = models['time'].decision_function(time_features)

    # 2. 스타일 점수 분포 (Cosine Similarity)
    # 이미 matrix가 있으므로, 자기 자신과의 유사도(1.0)는 의미 없지만, 
    # 여기서는 '평균적인 정상 메시지들이 서로 얼마나 유사한지' 혹은 
    # '메시지들이 모델 기준(Center)과 얼마나 가까운지'를 보여주면 좋습니다.
    # 편의상 'Normal Range' 시각화를 위해 여기선 matrix 내부 값들의 분포를 대략적으로 사용하거나 생략합니다.
    # 대신, 시각화 단계에서 '안전 구간(Safe Zone)'을 표시하겠습니다.
else:
    baseline_time_scores = []

# ---------------------------------------------------------
# 4. 입력 시뮬레이션
# ---------------------------------------------------------
col_input, col_result = st.columns([1, 1.5])

with col_input:
    st.subheader("📝 New Commit Input")
    commit_date = st.date_input("Date", datetime.now())
    commit_time = st.time_input("Time", datetime.now().time())
    commit_msg = st.text_area("Message", "Fixed typo in jail configuration")
    
    code_examples = {
        "Normal (Simple Fix)": "if self.enabled:\n    return self.process_filter()",
        "Anomaly (Malicious)": "import os\nos.system('rm -rf /') # 해킹 코드",
        "Anomaly (Obfuscated)": "eval(base64.b64decode('...'))"
    }
    code_choice = st.selectbox("Code Example", list(code_examples.keys()))
    commit_code = st.text_area("Code Diff", code_examples[code_choice], height=150)

    analyze_btn = st.button("🔍 Analyze Comparison", type="primary")

# ---------------------------------------------------------
# 5. 분석 및 비교 그래프
# ---------------------------------------------------------
if analyze_btn:
    from detector_code import get_code_embedding
    from sklearn.metrics.pairwise import cosine_similarity
    
    # --- 점수 계산 ---
    # 1. Time
    dt = datetime.combine(commit_date, commit_time)
    curr_time_score = models["time"].decision_function([[dt.hour, dt.weekday()]])[0]
    
    # 2. Style
    msg_vec = models["vectorizer"].transform([commit_msg])
    curr_style_score = cosine_similarity(msg_vec, models["matrix"]).max()
    
    # 3. Code
    code_vec = get_code_embedding(commit_code, tokenizer, bert_model, device)
    curr_code_score = models["clf_code"].decision_function([code_vec])[0]
    
    # --- 판정 ---
    is_time_anomaly = curr_time_score < 0
    is_style_anomaly = curr_style_score < threshold
    is_code_anomaly = curr_code_score < 0
    
    risks = []
    if is_time_anomaly: risks.append("Time")
    if is_style_anomaly: risks.append("Style")
    if is_code_anomaly: risks.append("Code")

    # --- 시각화 (비교 그래프) ---
    with col_result:
        st.subheader("📊 Comparison with Normal Patterns")
        
        # (A) 종합 결과 박스
        if len(risks) >= 2:
            st.error(f"🚨 CRITICAL: 차단됨 (위험요소: {', '.join(risks)})")
        elif len(risks) == 1:
            st.warning(f"⚠️ WARNING: 주의 (위험요소: {', '.join(risks)})")
        else:
            st.success("✅ PASSED: 정상 기여")

        # (B) 그래프 1: Time Score Distribution
        st.markdown("#### 1. 시간 패턴 비교 (Time Score)")
        fig_time = go.Figure()

        # 정상 분포 (히스토그램)
        if len(baseline_time_scores) > 0:
            fig_time.add_trace(go.Histogram(
                x=baseline_time_scores,
                name='Normal History',
                marker_color='lightgray',
                opacity=0.7
            ))

        # 현재 점수 (마커)
        fig_time.add_trace(go.Scatter(
            x=[curr_time_score], y=[0], # y는 바닥에 표시
            mode='markers+text',
            name='Current Input',
            marker=dict(size=15, color='red' if is_time_anomaly else 'blue'),
            text=['YOU'], textposition="top center"
        ))
        
        # 기준선 (0.0)
        fig_time.add_vline(x=0.0, line_dash="dash", line_color="black", annotation_text="Threshold (0.0)")
        fig_time.update_layout(
            barmode='overlay', 
            height=200, 
            margin=dict(l=20, r=20, t=30, b=20),
            xaxis_title="Score (음수=이상이 시간, 양수=정상 시간)"
        )
        st.plotly_chart(fig_time, use_container_width=True)

        # (C) 그래프 2: Style & Code Score (Bar Chart Comparison)
        st.markdown("#### 2. 스타일 및 코드 검증")
        
        # 막대 그래프로 Threshold vs Current 비교
        fig_bar = go.Figure()
        
        # Style
        fig_bar.add_trace(go.Bar(
            y=['Language Style', 'Code Style'],
            x=[curr_style_score, curr_code_score],
            orientation='h',
            name='Current Score',
            marker_color=['red' if is_style_anomaly else 'blue', 'red' if is_code_anomaly else 'blue']
        ))
        
        # Threshold Lines
        # 스타일 기준선
        fig_bar.add_vline(x=threshold, line_dash="dot", line_color="green", annotation_text=f"Style Limit ({threshold})")
        # 코드 기준선 (SVM 기준 0)
        fig_bar.add_vline(x=0.0, line_dash="dot", line_color="green", annotation_text="Code Limit (0.0)")
        
        fig_bar.update_layout(
            height=200,
            margin=dict(l=20, r=20, t=30, b=20),
            xaxis_title="Similarity / Decision Function Score",
            xaxis=dict(range=[-0.5, 1.1]) # 범위 고정
        )
        st.plotly_chart(fig_bar, use_container_width=True)

        st.info("💡 팁: 'Time Score' 그래프에서 회색 막대는 과거 정상 커밋들의 분포입니다. 빨간 점이 회색 분포에서 멀리 떨어질수록 이상 징후입니다.")
