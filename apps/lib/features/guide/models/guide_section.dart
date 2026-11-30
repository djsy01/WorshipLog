import 'package:flutter/material.dart';

typedef GuideStep = ({String title, String description});

class GuideSection {
  const GuideSection(this.icon, this.title, this.steps);

  final IconData icon;
  final String title;
  final List<GuideStep> steps;
}
