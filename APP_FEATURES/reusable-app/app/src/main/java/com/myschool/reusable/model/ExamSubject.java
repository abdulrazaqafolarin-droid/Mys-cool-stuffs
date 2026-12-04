package com.myschool.reusable.model;

/** A selected subject plus how many questions to draw from it. */
public class ExamSubject {
    public Subject subject;
    public int limit;

    public ExamSubject(Subject subject, int limit) {
        this.subject = subject;
        this.limit = limit;
    }

    @Override public String toString() {
        return subject == null ? "" : subject.title;
    }
}
