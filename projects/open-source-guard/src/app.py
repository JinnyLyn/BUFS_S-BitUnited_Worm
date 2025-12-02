import streamlit as st
import joblib
import os
import torch
from datetime import datetime
import plotly.graph_objects as go
from transformers import RobertaTokenizer, RobertaModel, logging as hf_logging

# Suppress transformers warnings
hf_logging.set_verbosity_error()


@st.cache_resource
def load_models():
    """Load pre-trained models and tokenizer."""
    BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

    paths = {
            "time": os.path.join(BASE_DIR, "model_time.pkl"),
            "style": os.path.join(BASE_DIR, "model_style.pkl"),
            "matrix": os.path.join(BASE_DIR, "model_style_matrix.pkl"),
            "code": os.path.join(BASE_DIR, "model_code.pkl"),
    }

    try:
        models = {
                "time": joblib.load(paths["time"]),
                "vectorizer": joblib.load(paths["style"]),
                "matrix": joblib.load(paths["matrix"]),
                "clf_code": joblib.load(paths["code"]),
        }

        # CodeBERT (GPU/CPU)
        device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
        tokenizer = RobertaTokenizer.from_pretrained("microsoft/codebert-base")
        bert_model = RobertaModel.from_pretrained("microsoft/codebert-base")
        bert_model.to(device)
        
        return models, tokenizer, bert_model, device
    except Exception as e:
        st.error(f"모델 로딩 실패: {e}")
        return None, None, None, None

# ------------------------------------------------
# 2. UI 레이아웃
# ------------------------------------------------
st.title("Open Source Guard Control Center")
st.markdown("### 다중 모달 기반 기여자 행위검증 시스템")

# 사이드바 설정
st.sidebar.header("System Settings")
threshold = st.sidebar.slider("Style Threshold (민감도)", 0.0, 1.0, 0.4)

# 모델 로딩
models, tokenizer, bert_model, device = load_models()

if models:
    st.sidebar.success(f"System Online ({device})")
else:
    st.stop()

# ------------------------------------------------
# 3. 입력 시뮬레이션
# ------------------------------------------------
col1, col2 = st.columns([1, 1])

with col1:
    st.subheader("New Commit Simulation")
    commit_date = st.date_input("Commit Date", datetime.now())
    commit_time = st.time_input("Commit Time", datetime.now().time())
    commit_msg = st.text_area("Commit Message", "Fixed typo in jail configuration")
    
    # 예시 코드들
    code_examples = {
        "Normal (Config Fix)": "if self.enabled:\n    return self.process_filter()",
        "Anomaly (System Command)": "import os\nos.system('rm -rf /')",
        "Anomaly (Obfuscated)": "eval(base64.b64decode('...'))"
    }
    code_choice = st.selectbox("Code Snippet Example", list(code_examples.keys()))
    commit_code = st.text_area("Code Diff", code_examples[code_choice], height=150)

    analyze_btn = st.button("🔍 Analyze Commit", type="primary")

# ---------------------------------------------------------
# 4. 분석 엔진 가동
# ---------------------------------------------------------
if analyze_btn:
    from detector_code import get_code_embedding # 함수 재사용
    
    # (1) 시간 분석
    dt = datetime.combine(commit_date, commit_time)
    time_score = models["time"].decision_function([[dt.hour, dt.weekday()]])[0]
    
    # (2) 스타일 분석
    msg_vec = models["vectorizer"].transform([commit_msg])
    from sklearn.metrics.pairwise import cosine_similarity
    style_score = cosine_similarity(msg_vec, models["matrix"]).max()
    
    # (3) 코드 분석
    code_vec = get_code_embedding(commit_code, tokenizer, bert_model, device)
    code_score = models["clf_code"].decision_function([code_vec])[0]

    # 판정 로직
    is_time_anomaly = time_score < 0
    is_style_anomaly = style_score < threshold
    is_code_anomaly = code_score < 0
    
    risks = []
    if is_time_anomaly: risks.append("Time")
    if is_style_anomaly: risks.append("Style")
    if is_code_anomaly: risks.append("Code")

    # ---------------------------------------------------------
    # 5. 결과 시각화 (게이지 차트)
    # ---------------------------------------------------------
    with col2:
        st.subheader("📊 Analysis Result")
        
        # 최종 등급 표시
        if len(risks) >= 2:
            st.error(f"🚨 CRITICAL ALERT\n\nPanic Button Triggered!")
        elif len(risks) == 1:
            st.warning(f"⚠️ WARNING\n\nAdministrator Review Required")
        else:
            st.success(f"✅ PASSED\n\nVerified Contributor")

        # 게이지 차트 그리기 (Plotly)
        fig = go.Figure()

        # Time Score
        fig.add_trace(go.Indicator(
            mode = "gauge+number", value = time_score,
            title = {'text': "Time Score"},
            gauge = {'axis': {'range': [-0.5, 0.5]}, 'bar': {'color': "red" if is_time_anomaly else "blue"}},
            domain = {'row': 0, 'column': 0}))

        # Style Score
        fig.add_trace(go.Indicator(
            mode = "gauge+number", value = style_score,
            title = {'text': "Style Score"},
            gauge = {'axis': {'range': [0, 1]}, 'threshold': {'line': {'color': "red", 'width': 4}, 'thickness': 0.75, 'value': threshold}},
            domain = {'row': 0, 'column': 1}))
            
        # Code Score
        fig.add_trace(go.Indicator(
            mode = "gauge+number", value = code_score,
            title = {'text': "Code Score"},
            gauge = {'axis': {'range': [-0.5, 0.5]}, 'bar': {'color': "red" if is_code_anomaly else "blue"}},
            domain = {'row': 1, 'column': 0}))

        fig.update_layout(grid = {'rows': 2, 'columns': 2, 'pattern': "independent"}, height=400)
        st.plotly_chart(fig, use_container_width=True)
        
        st.info(f"Detected Risks: {', '.join(risks) if risks else 'None'}")
