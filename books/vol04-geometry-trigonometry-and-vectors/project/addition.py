"""A one-minute film: why sin(a + b) = sin a cos b + cos a sin b.

Preview:  manim -pql addition.py AdditionFormula
Final:    manim -qh  addition.py AdditionFormula
"""
from math import cos, pi, sin

from manim import *

R = 4.7                                # radius of the unit circle on the screen
CENTER = LEFT * 4.5 + DOWN * 3         # its center on the screen


def pt(x, y):
    """The place on the screen of the point with the coordinates (x, y)."""
    return CENTER + R * (x * RIGHT + y * UP)


class AdditionFormula(Scene):
    def construct(self):
        a, b = 35 * pi / 180, 40 * pi / 180

        # Shot 1: the question
        question = MathTex(r"\sin(\alpha+\beta) = \;?", font_size=64)
        wrong = MathTex(r"\sin 30^\circ+\sin 60^\circ \approx 1.37, \quad\text{but } \sin 90^\circ = 1", font_size=48)
        wrong.next_to(question, DOWN, buff=0.8)
        self.play(Write(question))
        self.wait(1)
        self.play(FadeIn(wrong))
        self.wait(3)
        self.play(FadeOut(wrong), question.animate.scale(0.75).to_corner(UR))

        # Shot 2: turn by a, then by b
        axes = VGroup(
            Arrow(pt(-0.25, 0), pt(1.15, 0), buff=0, stroke_width=3),
            Arrow(pt(0, -0.15), pt(0, 1.15), buff=0, stroke_width=3),
        )
        arc = Arc(radius=R, start_angle=0, angle=pi / 2, arc_center=CENTER, color=GRAY, stroke_opacity=0.35)
        self.play(Create(axes), Create(arc))
        ray = Line(pt(0, 0), pt(1, 0), color=WHITE)
        self.add(ray)
        self.play(Rotate(ray, a, about_point=CENTER), run_time=2)
        angle_a = Arc(radius=0.9, start_angle=0, angle=a, arc_center=CENTER, color=YELLOW)
        name_a = MathTex(r"\alpha").move_to(CENTER + 1.2 * (cos(a / 2) * RIGHT + sin(a / 2) * UP))
        self.play(Create(angle_a), Write(name_a))
        ray2 = ray.copy().set_color(BLUE)
        self.play(Rotate(ray2, b, about_point=CENTER), run_time=2)
        angle_b = Arc(radius=0.7, start_angle=a, angle=b, arc_center=CENTER, color=BLUE)
        name_b = MathTex(r"\beta").move_to(
            CENTER + 1.0 * (cos(a + b / 2) * RIGHT + sin(a + b / 2) * UP))
        P = pt(cos(a + b), sin(a + b))
        dot = Dot(P, color=BLUE)
        self.play(Create(angle_b), Write(name_b), FadeIn(dot))
        self.wait(1)

        # Shot 3: two steps lead to the same point
        F = pt(cos(b) * cos(a), cos(b) * sin(a))
        step1 = Line(pt(0, 0), F, color=GREEN, stroke_width=8)
        step2 = Line(F, P, color=ORANGE, stroke_width=8)
        label1 = MathTex(r"\cos\beta", color=GREEN, font_size=40).next_to(step1.point_from_proportion(0.6), DR, buff=0.12)
        label2 = MathTex(r"\sin\beta", color=ORANGE, font_size=40).next_to(step2.get_center(), DL, buff=0.1)
        corner = RightAngle(step1, step2, length=0.2, quadrant=(-1, 1))
        self.play(Create(step1), Write(label1), run_time=2)
        self.play(Create(step2), Write(label2), Create(corner), run_time=2)
        self.wait(2)

        # Shot 4: the height of each step
        h1 = Line(pt(cos(b) * cos(a), 0), F, color=GREEN)
        Q = pt(cos(b) * cos(a), sin(a + b))
        h2 = Line(F, Q, color=ORANGE)
        top = DashedLine(P, Q, color=GRAY)
        self.play(Create(h1))
        text1 = MathTex(r"\sin\alpha\cos\beta", color=GREEN, font_size=40).next_to(h1, RIGHT, buff=0.15)
        self.play(Write(text1), arc.animate.set_stroke(opacity=0.1))
        self.wait(1)
        self.play(Create(top), Create(h2))
        angle_f = Arc(radius=0.75, start_angle=pi / 2, angle=a, arc_center=F, color=YELLOW)
        name_f = MathTex(r"\alpha", font_size=40).move_to(
            F + 1.0 * (cos(pi / 2 + a / 2) * RIGHT + sin(pi / 2 + a / 2) * UP))
        self.play(Create(angle_f), Write(name_f))
        text2 = MathTex(r"\cos\alpha\sin\beta", color=ORANGE, font_size=40).next_to(h2, RIGHT, buff=0.15)
        self.play(Write(text2))
        self.wait(3)

        # Shot 5: compare
        height = Line(pt(cos(a + b), 0), P, color=BLUE, stroke_width=8)
        self.play(FadeOut(label1, label2, name_a, name_b, angle_a, angle_b), run_time=0.7)
        self.play(Create(height), run_time=2)
        answer = MathTex(r"\sin(\alpha+\beta)", "=", r"\sin\alpha\cos\beta", "+", r"\cos\alpha\sin\beta", font_size=44)
        answer[0].set_color(BLUE)
        answer[2].set_color(GREEN)
        answer[4].set_color(ORANGE)
        answer.to_corner(UR)
        self.play(ReplacementTransform(question, answer))
        self.wait(4)

        # Shot 6: a second angle, with numbers
        check = MathTex(
            r"\alpha=45^\circ,\ \beta=30^\circ:\quad "
            r"\tfrac{\sqrt2}2\cdot\tfrac{\sqrt3}2+\tfrac{\sqrt2}2\cdot\tfrac12\approx 0.966=\sin 75^\circ",
            font_size=34).next_to(answer, DOWN, buff=0.5).to_edge(RIGHT)
        picture_now = VGroup(step1, step2, corner, h1, h2, top, text1, text2, height,
                             ray, ray2, dot, angle_f, name_f)
        self.play(picture_now.animate.set_opacity(0.25), run_time=0.5)
        self.play(Write(check), run_time=2.5)
        self.wait(2.5)

        # Shot 7: let the angle move; both sides stay equal
        self.play(*[FadeOut(m) for m in (
            step1, step2, corner, h1, h2, top, text1, text2, height,
            ray2, dot, angle_f, name_f, check)], ray.animate.set_opacity(1))
        t = ValueTracker(b)

        def picture():
            s = t.get_value()
            foot = pt(cos(s) * cos(a), cos(s) * sin(a))
            tip = pt(cos(a + s), sin(a + s))
            level = pt(cos(s) * cos(a), sin(a + s))
            return VGroup(
                Line(pt(0, 0), foot, color=GREEN, stroke_width=8),
                Line(foot, tip, color=ORANGE, stroke_width=8),
                Line(pt(cos(s) * cos(a), 0), foot, color=GREEN),
                Line(foot, level, color=ORANGE),
                Line(pt(cos(a + s), 0), tip, color=BLUE, stroke_width=8),
                Dot(tip, color=BLUE),
            )

        moving = always_redraw(picture)
        self.play(FadeIn(moving))
        self.play(t.animate.set_value(8 * pi / 180), run_time=4)
        self.play(t.animate.set_value(50 * pi / 180), run_time=5)
        self.wait(2)
        self.play(FadeOut(moving, ray, axes, arc), answer.animate.move_to(ORIGIN).scale(1.2))
        self.wait(3)
