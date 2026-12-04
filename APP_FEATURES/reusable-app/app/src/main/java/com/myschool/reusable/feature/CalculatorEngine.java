package com.myschool.reusable.feature;

import java.util.ArrayList;
import java.util.List;

/**
 * Calculator used by the study/exam tools. Reproduces the four operations and
 * square root from com.myschool.calculator.*, plus a small expression parser so
 * the same engine can power a text calculator.
 */
public final class CalculatorEngine {

    public enum Op { ADD, SUBTRACT, MULTIPLY, DIVIDE }

    private CalculatorEngine() {}

    public static double apply(Op op, double a, double b) {
        switch (op) {
            case ADD: return a + b;
            case SUBTRACT: return a - b;
            case MULTIPLY: return a * b;
            case DIVIDE: return b == 0 ? Double.NaN : a / b;
            default: return Double.NaN;
        }
    }

    public static double apply(String op, double a, double b) {
        if (op == null) return Double.NaN;
        String s = op.trim();
        if ("+".equals(s) || "add".equalsIgnoreCase(s)) return apply(Op.ADD, a, b);
        if ("-".equals(s) || "minus".equalsIgnoreCase(s) || "subtract".equalsIgnoreCase(s))
            return apply(Op.SUBTRACT, a, b);
        if ("*".equals(s) || "x".equalsIgnoreCase(s) || "multiply".equalsIgnoreCase(s))
            return apply(Op.MULTIPLY, a, b);
        if ("/".equals(s) || "divide".equalsIgnoreCase(s)) return apply(Op.DIVIDE, a, b);
        return Double.NaN;
    }

    public static double sqrt(double value) {
        return value < 0 ? Double.NaN : Math.sqrt(value);
    }

    /** Formats without trailing ".0" for whole numbers. */
    public static String format(double value) {
        if (Double.isNaN(value)) return "Error";
        if (Double.isInfinite(value)) return "Infinity";
        if (value == Math.rint(value) && Math.abs(value) < 1e15) {
            return String.valueOf((long) value);
        }
        return String.valueOf(value);
    }

    /** Evaluates +, -, *, /, parentheses, unary minus and sqrt(...). */
    public static double evaluate(String expression) {
        if (expression == null || expression.trim().isEmpty()) return Double.NaN;
        Parser parser = new Parser(expression);
        double value = parser.parseExpression();
        parser.skipSpaces();
        if (!parser.atEnd()) return Double.NaN;
        return value;
    }

    private static final class Parser {
        private final String s;
        private int i;

        Parser(String s) { this.s = s; }

        boolean atEnd() { return i >= s.length(); }

        void skipSpaces() { while (i < s.length() && Character.isWhitespace(s.charAt(i))) i++; }

        double parseExpression() {
            double value = parseTerm();
            while (true) {
                skipSpaces();
                if (i < s.length() && (s.charAt(i) == '+' || s.charAt(i) == '-')) {
                    char op = s.charAt(i++);
                    double rhs = parseTerm();
                    value = op == '+' ? value + rhs : value - rhs;
                } else return value;
            }
        }

        double parseTerm() {
            double value = parseFactor();
            while (true) {
                skipSpaces();
                if (i < s.length() && (s.charAt(i) == '*' || s.charAt(i) == '/')) {
                    char op = s.charAt(i++);
                    double rhs = parseFactor();
                    value = op == '*' ? value * rhs : (rhs == 0 ? Double.NaN : value / rhs);
                } else return value;
            }
        }

        double parseFactor() {
            skipSpaces();
            if (i >= s.length()) return Double.NaN;
            char c = s.charAt(i);
            if (c == '+') { i++; return parseFactor(); }
            if (c == '-') { i++; return -parseFactor(); }
            if (c == '(') {
                i++;
                double v = parseExpression();
                skipSpaces();
                if (i < s.length() && s.charAt(i) == ')') i++;
                return v;
            }
            if (s.regionMatches(true, i, "sqrt", 0, 4)) {
                i += 4;
                skipSpaces();
                double v = parseFactor();
                return sqrt(v);
            }
            int start = i;
            while (i < s.length()) {
                char d = s.charAt(i);
                if (Character.isDigit(d) || d == '.') i++;
                else break;
            }
            if (start == i) return Double.NaN;
            try {
                return Double.parseDouble(s.substring(start, i));
            } catch (NumberFormatException e) {
                return Double.NaN;
            }
        }
    }
}
