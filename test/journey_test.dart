import 'package:flutter_test/flutter_test.dart';
import 'package:pushparaj_portfolio/content/portfolio_content.dart';
import 'package:pushparaj_portfolio/motion/scroll_progress.dart';

void main() {
  test('the reading line fills a box as it scrolls past', () {
    const vh = 1000.0; // line at 620
    expect(ScrollProgress.depth(800, 300, vh), 0, reason: 'not reached');
    expect(ScrollProgress.depth(500, 300, vh), 120);
    expect(ScrollProgress.depth(-100, 300, vh), 300, reason: 'passed');
  });

  test('progress runs from the bottom of the window to its upper third', () {
    const vh = 1000.0;
    expect(ScrollProgress.between(900, vh), 0);
    expect(ScrollProgress.between(850, vh), 0);
    expect(ScrollProgress.between(575, vh), closeTo(0.5, 1e-9));
    expect(ScrollProgress.between(300, vh), 1);
    expect(ScrollProgress.between(-200, vh), 1);
  });

  test('the journey mirrors the resume: every role, award and the degree', () {
    const m = PortfolioContent.milestones;
    final roles = m.where((x) => x.kind == MilestoneKind.role).toList();
    expect(roles.length, PortfolioContent.roles.length);
    // Roles are listed newest first; the journey runs oldest first.
    for (final (i, role) in PortfolioContent.roles.reversed.indexed) {
      expect(roles[i].title, role.title);
      final company = role.company.split(' ').first;
      expect(roles[i].detail, contains(company));
      expect(roles[i].date, role.period.split(' — ').first);
      expect(roles[i].current, role.current);
    }
    final awards = m.where((x) => x.kind == MilestoneKind.award);
    expect(awards.map((a) => a.title),
        PortfolioContent.awards.map((a) => a.title));
    expect(
        awards.map((a) => a.date), PortfolioContent.awards.map((a) => a.date));
    final degree = m.firstWhere((x) => x.kind == MilestoneKind.education);
    expect(degree.title, PortfolioContent.education.degree);
    expect(degree.detail, PortfolioContent.education.school);
    expect(m.where((x) => x.current).length, 1);
  });
}
