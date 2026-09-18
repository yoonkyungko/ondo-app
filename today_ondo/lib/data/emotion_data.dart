import 'package:flutter/material.dart';

class EmotionLevel {
  final int level;
  final String label;
  final Color color;
  const EmotionLevel({required this.level, required this.label, required this.color});
}

class EmotionData {
  static const levels = [
    EmotionLevel(level: 5, label: '좋아',      color: Color(0xFFFF8A65)),
    EmotionLevel(level: 4, label: '괜찮아',    color: Color(0xFF81C784)),
    EmotionLevel(level: 3, label: '그냥 그래', color: Color(0xFFC8BFB0)),
    EmotionLevel(level: 2, label: '별로야',    color: Color(0xFF7986CB)),
    EmotionLevel(level: 1, label: '힘들어',    color: Color(0xFFBA68C8)),
  ];

  static const detailEmotions = {
    5: ['기뻐', '뿌듯해', '설레', '사랑스러워'],
    4: ['평온해', '만족해', '감사해', '여유로워'],
    3: ['그냥 그래', '멍해', '지루해', '흐릿해'],
    2: ['피곤해', '답답해', '불안해', '외로워'],
    1: ['무기력', '슬퍼', '화나', '공허해'],
  };

  static Color levelColor(int level) =>
      levels.firstWhere((e) => e.level == level).color;

  static String levelLabel(int level) =>
      levels.firstWhere((e) => e.level == level).label;

  // ponytail: 이모지 임시 사용 — OS별 렌더링 차이 있음, 디자이너 에셋 수령 후 Image.asset으로 교체
  static String emoji(int level) {
    const emojis = {5: '😊', 4: '🙂', 3: '😐', 2: '😕', 1: '😞'};
    return emojis[level] ?? '😐';
  }

  static String formatDate(DateTime date) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.month}월 ${date.day}일 ${weekdays[date.weekday - 1]}요일';
  }
}
