'''
디폴트 인수 (Default Argument)란 함수의 매개변수에 기본값을 미리 지정해 놓는 것입니다. 호출 시 해당 인수를 생략하면 디폴트 값이 사용되게 됩니다.
아래 예제를 보시면, greet()함수는 두개의 인수를 받고, 첫 호출처럼 전달된 인수가 없을 경우, 함수 정의 시 지정해둔 디폴트 인수(message의 기본값, "Hello")를 사용하게 됩니다.
'''
def greet(name, message="Hello"):
    print(f"{message}, {name}!")

greet("Alice")
greet("Bob", "Hi")


'''
키워드 인수 (Keyword Argument)란 함수 호출 시 인수를 이름=값 형식으로 명시하여 전달하는 것입니다.
함수 정의시의 인수의 순서와 상관없이 어떤 매개변수에 어떤 값을 줄지 명확히 표기할 수 있다는 장점이 있습니다.

아래 예제를 보시면, introduce()함수를 호출할 때, 정의했던 순서와 관계없이 직접 이름과 값 모두를 적어서 전달하게 됩니다.
'''
def introduce(name, age, country):
    print(f"이름: {name}\n나이: {age}\n국적: {country}")

introduce(age=24, name="진서", country="대한민국")
