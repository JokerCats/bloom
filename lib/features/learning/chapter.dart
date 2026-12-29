enum ChapterState {
  completed('已完成'),
  current('正在学习'),
  locked('待解锁');

  const ChapterState(this.label);
  final String label;
}

class Chapter {
  const Chapter(this.title, this.subtitle, this.state, this.minutes);
  final String title;
  final String subtitle;
  final ChapterState state;
  final int minutes;
}

const demoChapters = [
  Chapter('自我介绍', 'Introduce yourself', ChapterState.completed, 8),
  Chapter('日常问候', 'Everyday greetings', ChapterState.current, 12),
  Chapter('描述日常生活', 'Daily routines', ChapterState.locked, 10),
  Chapter('情景对话', 'Everyday conversations', ChapterState.locked, 10),
];
