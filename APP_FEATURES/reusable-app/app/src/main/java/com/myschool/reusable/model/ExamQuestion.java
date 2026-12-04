package com.myschool.reusable.model;

/** A question inside an exam session, with its display number and selected answer. */
public class ExamQuestion {
    public Question question;
    public int questionNumber;
    public int userAnswerIndex = -1;

    public ExamQuestion(Question question, int questionNumber) {
        this.question = question;
        this.questionNumber = questionNumber;
    }

    public boolean isAnswered() {
        return userAnswerIndex >= 0;
    }

    public boolean isCorrect() {
        return question != null && question.isCorrect(userAnswerIndex);
    }
}
