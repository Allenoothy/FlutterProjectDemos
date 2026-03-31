import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: CanvasTetris(),
  ));
}

class GameRecord {
  final int score;
  final int lines;
  final String date;
  final int duration;

  GameRecord({
    required this.score,
    required this.lines,
    required this.date,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
    'score': score,
    'lines': lines,
    'date': date,
    'duration': duration,
  };

  static GameRecord fromJson(Map<String, dynamic> json) => GameRecord(
    score: json['score'],
    lines: json['lines'],
    date: json['date'],
    duration: json['duration'],
  );
}

class CanvasTetris extends StatefulWidget {
  const CanvasTetris({super.key});

  @override
  State<CanvasTetris> createState() => _CanvasTetrisState();
}

class _CanvasTetrisState extends State<CanvasTetris> {
  final int rows = 20;
  final int cols = 10;

  late List<List<bool>> board;
  Tetromino? currentBlock;
  int score = 0;
  int totalLines = 0;
  bool gameOver = false;
  bool isPaused = false;
  Timer? fallTimer;
  Stopwatch? gameStopwatch;

  double cellSize = 0;
  double offsetX = 0;
  double offsetY = 0;

  List<int> flashLines = [];
  bool isFlashing = false;
  final Duration flashDur = const Duration(milliseconds: 500);

  final random = Random();

  // 可拖动菜单坐标
  double menuX = 20;
  double menuY = 60;

  @override
  void initState() {
    super.initState();
    initGame();
  }

  void initGame() {
    board = List.generate(rows, (_) => List.filled(cols, false));
    score = 0;
    totalLines = 0;
    gameOver = false;
    isPaused = false;
    flashLines.clear();
    isFlashing = false;
    gameStopwatch = Stopwatch()..start();
    spawnBlock();
    startFallTimer();
  }

  void togglePause() {
    if (gameOver) return;
    setState(() {
      isPaused = !isPaused;
      if (isPaused) {
        gameStopwatch?.stop();
      } else {
        gameStopwatch?.start();
      }
    });
  }

  void forceEndGame() {
    if (gameOver) return;
    setState(() {
      gameOver = true;
      isPaused = false;
    });
    fallTimer?.cancel();
    gameStopwatch?.stop();
    saveRecord();
  }

  void goRecordPage(BuildContext ctx) async {
    if (!isPaused && !gameOver) {
      setState(() {
        isPaused = true;
        gameStopwatch?.stop();
      });
    }
    await Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => GameRecordPage(
          curScore: score,
          curLines: totalLines,
          curSec: gameStopwatch?.elapsed.inSeconds ?? 0,
          isPlaying: !gameOver,
        ),
      ),
    );
  }

  void spawnBlock() {
    currentBlock = Tetromino.random(cols ~/ 2 - 2, 0);
    if (checkCollision(currentBlock!)) {
      setState(() => gameOver = true);
      fallTimer?.cancel();
      gameStopwatch?.stop();
      saveRecord();
    }
  }

  bool checkCollision(Tetromino block) {
    for (Offset p in block.getBlocks()) {
      int x = block.x + p.dx.toInt();
      int y = block.y + p.dy.toInt();
      if (x < 0 || x >= cols || y >= rows) return true;
      if (y >= 0 && board[y][x]) return true;
    }
    return false;
  }

  void moveLeft() {
    if (gameOver || isFlashing || isPaused) return;
    setState(() {
      currentBlock!.x--;
      if (checkCollision(currentBlock!)) currentBlock!.x++;
    });
  }

  void moveRight() {
    if (gameOver || isFlashing || isPaused) return;
    setState(() {
      currentBlock!.x++;
      if (checkCollision(currentBlock!)) currentBlock!.x--;
    });
  }

  void rotate() {
    if (gameOver || isFlashing || isPaused) return;
    setState(() {
      currentBlock!.rotate();
      if (checkCollision(currentBlock!)) currentBlock!.rotateBack();
    });
  }

  void moveDown() {
    if (gameOver || isFlashing || isPaused) return;
    setState(() {
      currentBlock!.y++;
      if (checkCollision(currentBlock!)) {
        currentBlock!.y--;
        landBlock();
      }
    });
  }

  void landBlock() {
    for (Offset p in currentBlock!.getBlocks()) {
      int x = currentBlock!.x + p.dx.toInt();
      int y = currentBlock!.y + p.dy.toInt();
      if (y >= 0) board[y][x] = true;
    }
    startClearWithFlash();
  }

  void startClearWithFlash() {
    List<int> fulls = [];
    for (int i = rows - 1; i >= 0; i--) {
      if (board[i].every((e) => e)) fulls.add(i);
    }
    if (fulls.isEmpty) {
      spawnBlock();
      return;
    }
    setState(() {
      flashLines = fulls;
      isFlashing = true;
    });
    Future.delayed(flashDur, () {
      doClearLines(fulls);
    });
  }

  void doClearLines(List<int> fulls) {
    int lines = fulls.length;
    totalLines += lines;
    for (int line in fulls) {
      for (int j = line; j > 0; j--) {
        board[j] = List.from(board[j - 1]);
      }
      board[0] = List.filled(cols, false);
    }
    setState(() {
      flashLines.clear();
      isFlashing = false;
      switch (lines) {
        case 1: score += 100; break;
        case 2: score += 300; break;
        case 3: score += 500; break;
        case 4: score += 800; break;
      }
    });
    spawnBlock();
  }

  void startFallTimer() {
    fallTimer?.cancel();
    fallTimer = Timer.periodic(const Duration(milliseconds: 500), (t) {
      if (!isFlashing && !isPaused) moveDown();
    });
  }

  Future<void> saveRecord() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final timeStr = "${now.month}/${now.day} ${now.hour}:${
        now.minute.toString().padLeft(2, '0')}";

    final record = GameRecord(
      score: score,
      lines: totalLines,
      date: timeStr,
      duration: gameStopwatch?.elapsed.inSeconds ?? 0,
    );

    List<String> records = prefs.getStringList('game_records') ?? [];
    records.insert(0, jsonEncode(record.toJson()));
    if (records.length > 30) records = records.sublist(0, 30);
    await prefs.setStringList('game_records', records);
  }

  @override
  void dispose() {
    fallTimer?.cancel();
    gameStopwatch?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: LayoutBuilder(
        builder: (context, constraints) {
          double maxW = constraints.maxWidth * 0.45;
          double maxH = constraints.maxHeight * 0.75;
          cellSize = min(maxW / cols, maxH / rows);
          offsetX = ((constraints.maxWidth - cellSize * cols) / 2);
          offsetY = ((constraints.maxHeight - cellSize * rows - 180) / 2);

          return Stack(
            children: [
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: GamePainter(
                  rows: rows,
                  cols: cols,
                  board: board,
                  block: currentBlock,
                  cell: cellSize,
                  x: offsetX,
                  y: offsetY,
                  score: score,
                  over: gameOver,
                  flashLines: flashLines,
                  isPaused: isPaused,
                ),
              ),

              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _btn(Icons.arrow_left, moveLeft),
                    _btn(Icons.arrow_downward, moveDown),
                    _btn(Icons.arrow_right, moveRight),
                    _btn(Icons.rotate_right, rotate),
                  ],
                ),
              ),

              // ==============================
              // ✅ 可拖动悬浮菜单（全平台不溢出）
              // ==============================
              SafeArea(
                child: Positioned(
                  left: menuX,
                  top: menuY,
                  child: GameToggleMenu(
                    isPaused: isPaused,
                    onTogglePause: togglePause,
                    onForceEnd: forceEndGame,
                    onRestart: initGame,
                    onGoRecord: () => goRecordPage(context),
                  ),
                ),
              ),

            ],
          );
        },
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 30,
        backgroundColor: Colors.grey[800],
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

class GamePainter extends CustomPainter {
  final int rows, cols;
  final List<List<bool>> board;
  final Tetromino? block;
  final double cell, x, y;
  final int score;
  final bool over, isPaused;
  final List<int> flashLines;

  GamePainter({
    required this.rows,
    required this.cols,
    required this.board,
    required this.block,
    required this.cell,
    required this.x,
    required this.y,
    required this.score,
    required this.over,
    required this.flashLines,
    required this.isPaused,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = Colors.grey[850]!;
    final grid = Paint()..color = Colors.grey[700]!..strokeWidth = 0.4;
    final live = Paint()..color = Colors.cyanAccent..style = PaintingStyle.fill;
    final fixed = Paint()..color = Colors.blueAccent..style = PaintingStyle.fill;
    final flashPaint = Paint()..color
      = Colors.redAccent.withValues(alpha: 0.7)..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(x, y, cell * cols, cell * rows), bg);
    for (int i = 0; i <= cols; i++) {
      canvas.drawLine(Offset(x + i * cell, y),
          Offset(x + i * cell, y + rows * cell), grid);
    }
    for (int i = 0; i <= rows; i++) {
      canvas.drawLine(Offset(x, y + i * cell),
          Offset(x + cols * cell, y + i * cell), grid);
    }

    for (int dy = 0; dy < rows; dy++) {
      for (int dx = 0; dx < cols; dx++) {
        if (flashLines.contains(dy)) {
          drawBlock(canvas, dx, dy, flashPaint);
        } else if (board[dy][dx]) {
          drawBlock(canvas, dx, dy, fixed);
        }
      }
    }

    if (block != null && !isPaused && !over) {
      for (Offset p in block!.getBlocks()) {
        int px = block!.x + p.dx.toInt();
        int py = block!.y + p.dy.toInt();
        drawBlock(canvas, px, py, live);
      }
    }

    final scoreTxt = TextPainter(
      text: TextSpan(text: "分数: $score",
          style: const TextStyle(color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    )..layout();
    scoreTxt.paint(canvas, Offset(x, y - 40));

    if (over) {
      final overTxt = TextPainter(
        text: const TextSpan(
          text: "游戏结束",
          style: TextStyle(color: Colors.red, fontSize: 36,
              fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.drawRect(Rect.fromLTWH(x + 20, y + 200, cell * cols - 40, 60),
          Paint()..color = Colors.black54);
      overTxt.paint(canvas, Offset(x + (cell * cols - overTxt.width) / 2,
          y + 205));
    }

    if (isPaused && !over) {
      final pauseTxt = TextPainter(
        text: const TextSpan(
          text: "已暂停",
          style: TextStyle(color: Colors.yellow, fontSize: 36,
              fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.drawRect(Rect.fromLTWH(x + 20, y + 200, cell * cols - 40, 60),
          Paint()..color = Colors.black54);
      pauseTxt.paint(canvas, Offset(x + (cell * cols - pauseTxt.width) / 2,
          y + 205));
    }
  }

  void drawBlock(Canvas canvas, int dx, int dy, Paint paint) {
    double left = x + dx * cell + 1;
    double top = y + dy * cell + 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, cell - 2, cell - 2),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant OldDelegate) => true;
}

class Tetromino {
  int x, y, type, dir;

  Tetromino({required this.x, required this.y,
    required this.type, this.dir = 0});

  static const List<List<List<Offset>>> shapes = [
    [
      [Offset(1, 0), Offset(0, 1), Offset(1, 1), Offset(2, 1)],
      [Offset(1, 0), Offset(1, 1), Offset(2, 1), Offset(1, 2)],
      [Offset(0, 1), Offset(1, 1), Offset(2, 1), Offset(1, 2)],
      [Offset(1, 0), Offset(0, 1), Offset(1, 1), Offset(1, 2)],
    ],
    [
      [Offset(0, 0), Offset(1, 0), Offset(0, 1), Offset(1, 1)],
      [Offset(0, 0), Offset(1, 0), Offset(0, 1), Offset(1, 1)],
      [Offset(0, 0), Offset(1, 0), Offset(0, 1), Offset(1, 1)],
      [Offset(0, 0), Offset(1, 0), Offset(0, 1), Offset(1, 1)],
    ],
    [
      [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(2, 1)],
      [Offset(2, 0), Offset(1, 1), Offset(2, 1), Offset(1, 2)],
      [Offset(0, 1), Offset(1, 1), Offset(1, 2), Offset(2, 2)],
      [Offset(1, 0), Offset(0, 1), Offset(1, 1), Offset(0, 2)],
    ],
    [
      [Offset(1, 0), Offset(2, 0), Offset(0, 1), Offset(1, 1)],
      [Offset(1, 0), Offset(1, 1), Offset(2, 1), Offset(2, 2)],
      [Offset(1, 1), Offset(2, 1), Offset(0, 2), Offset(1, 2)],
      [Offset(0, 0), Offset(0, 1), Offset(1, 1), Offset(1, 2)],
    ],
    [
      [Offset(0, 0), Offset(0, 1), Offset(0, 2), Offset(1, 2)],
      [Offset(0, 1), Offset(1, 1), Offset(2, 1), Offset(2, 2)],
      [Offset(1, 0), Offset(1, 1), Offset(1, 2), Offset(0, 2)],
      [Offset(0, 0), Offset(1, 0), Offset(2, 0), Offset(0, 1)],
    ],
    [
      [Offset(1, 0), Offset(1, 1), Offset(1, 2), Offset(0, 2)],
      [Offset(0, 0), Offset(0, 1), Offset(1, 1), Offset(2, 1)],
      [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(1, 2)],
      [Offset(0, 1), Offset(1, 1), Offset(2, 1), Offset(2, 0)],
    ],
    [
      [Offset(0, 1), Offset(1, 1), Offset(2, 1), Offset(3, 1)],
      [Offset(2, 0), Offset(2, 1), Offset(2, 2), Offset(2, 3)],
      [Offset(0, 2), Offset(1, 2), Offset(2, 2), Offset(3, 2)],
      [Offset(1, 0), Offset(1, 1), Offset(1, 2), Offset(1, 3)],
    ],
  ];

  factory Tetromino.random(int x, int y) {
    return Tetromino(x: x, y: y, type: Random().nextInt(7));
  }

  List<Offset> getBlocks() => shapes[type][dir % 4];
  void rotate() => dir++;
  void rotateBack() => dir--;
}

// ==========================
// 游戏记录页面
// ==========================
class GameRecordPage extends StatefulWidget {
  final int curScore;
  final int curLines;
  final int curSec;
  final bool isPlaying;

  const GameRecordPage({
    super.key,
    required this.curScore,
    required this.curLines,
    required this.curSec,
    required this.isPlaying,
  });

  @override
  State<GameRecordPage> createState() => _GameRecordPageState();
}

class _GameRecordPageState extends State<GameRecordPage> {
  List<GameRecord> records = [];

  @override
  void initState() {
    super.initState();
    loadRecords();
  }

  Future<void> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> list = prefs.getStringList('game_records') ?? [];
    setState(() {
      records = list.map((e) => GameRecord.fromJson(jsonDecode(e))).toList();
    });
  }

  // 清空记录 + 确认弹窗
  Future<void> clearRecords() async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[850],
        title: const Text(
          "确认清空",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "确定要清空所有游戏记录吗？\n此操作不可恢复！",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              "取消",
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              "确认清空",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('game_records');
      setState(() {
        records.clear();
      });
    }
  }

  void openDetail(GameRecord record, int index) {
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => RecordDetailPage(
          record: record,
          index: index,
        ),
        transitionsBuilder: (_, a, __, child) {
          return FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.0).animate(a),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[850],
        title: const Text(
          "游戏历史记录",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: const BackButton(color: Colors.white),
        actions: [
          TextButton(
            onPressed: clearRecords,
            child: const Text(
              "清空记录",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // 仅游戏进行中显示顶部实时卡片
          if (widget.isPlaying)
            Card(
              color: Colors.orange[800],
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "🔴 当前对局进行中",
                      style: TextStyle(color: Colors.white, fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "实时分数：${widget.curScore}",
                      style: const TextStyle(color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "已消行数：${widget.curLines}",
                      style: const TextStyle(color: Colors.white70,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "本局时长：${widget.curSec} 秒",
                      style: const TextStyle(color: Colors.white70,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          const Text(
            "📜 历史战绩（点击查看详情）",
            style: TextStyle(color: Colors.cyan, fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (records.isEmpty)
            const Center(
              child: Text(
                "暂无历史记录",
                style: TextStyle(color: Colors.white70, fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            )
          else
            ...records.asMap().entries.map((e) {
              int idx = e.key;
              GameRecord r = e.value;
              return InkWell(
                onTap: () => openDetail(r, idx + 1),
                child: Card(
                  color: Colors.grey[800],
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "分数: ${r.score}",
                              style: const TextStyle(color: Colors.cyan,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "消行: ${r.lines} 行",
                              style: const TextStyle(color: Colors.white70,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              r.date,
                              style: const TextStyle(color: Colors.white70,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "时长: ${r.duration}s",
                              style: const TextStyle(color: Colors.white54,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ==========================
// 记录详情页（带关闭按钮）
// ==========================
class RecordDetailPage extends StatelessWidget {
  final GameRecord record;
  final int index;

  const RecordDetailPage({super.key, required this.record,
    required this.index});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black38,
      body: Center(
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 30),
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                CustomPaint(
                  size: Size(double.infinity, 440),
                  painter: RecordDetailPainter(
                    record: record,
                    rank: index,
                  ),
                ),
                // 关闭按钮
                Positioned(
                  right: 10,
                  top: 10,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white,
                        size: 28),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RecordDetailPainter extends CustomPainter {
  final GameRecord record;
  final int rank;

  RecordDetailPainter({required this.record, required this.rank});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = Colors.grey[900]!;
    final border = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(20)),
      bg,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(20)),
      border,
    );

    _title(canvas, size, "第 $rank 局战绩");
    _item(canvas, 100, "最终分数", record.score.toString(), Colors.cyanAccent);
    _item(canvas, 160, "消除行数", "${record.lines} 行", Colors.greenAccent);
    _item(canvas, 220, "游戏时长", "${record.duration} 秒", Colors.yellowAccent);
    _item(canvas, 280, "游戏时间", record.date, Colors.pinkAccent);
  }

  void _title(Canvas canvas, Size size, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontSize: 28, color: Colors.white,
            fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, 40));
  }

  void _item(Canvas canvas, double y, String label,
      String value, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(text: "$label：", style: const TextStyle(fontSize: 20,
              color: Colors.white70,
              fontWeight: FontWeight.bold)),
          TextSpan(text: value, style: TextStyle(fontSize: 22,
              color: color,
              fontWeight: FontWeight.bold)),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(30, y));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ==========================
// 折叠游戏菜单（不会自动关闭）
// ==========================
class GameToggleMenu extends StatefulWidget {
  final bool isPaused;
  final VoidCallback onTogglePause;
  final VoidCallback onForceEnd;
  final VoidCallback onRestart;
  final VoidCallback onGoRecord;

  const GameToggleMenu({
    super.key,
    required this.isPaused,
    required this.onTogglePause,
    required this.onForceEnd,
    required this.onRestart,
    required this.onGoRecord,
  });

  @override
  State<GameToggleMenu> createState() => _GameToggleMenuState();
}

class _GameToggleMenuState extends State<GameToggleMenu> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: EdgeInsets.only(left: 10, top: 10),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _expanded = !_expanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "游戏菜单",
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white70,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),

          if (_expanded) ...[
            _menuBtn(
              text: widget.isPaused ? "继续" : "暂停",
              color: widget.isPaused ? Colors.green : Colors.orange,
              onTap: widget.onTogglePause,
            ),
            _menuBtn(
              text: "结束本局",
              color: Colors.redAccent,
              onTap: widget.onForceEnd,
            ),
            _menuBtn(
              text: "重新开始",
              color: Colors.blue,
              onTap: widget.onRestart,
            ),
            _menuBtn(
              text: "游戏记录",
              color: Colors.teal,
              onTap: widget.onGoRecord,
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _menuBtn({
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            onTap();
            setState(() {
              _expanded = false;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}