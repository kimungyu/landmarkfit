import 'package:flutter/material.dart';

void main() {
  runApp(const LandmarkFitApp());
}

class LandmarkFitApp extends StatelessWidget {
  const LandmarkFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Landmark FIT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'sans-serif',
        scaffoldBackgroundColor: const Color(0xFFF8F4EC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD9C7A3),
          primary: const Color(0xFFB89B72),
          secondary: const Color(0xFFE8DCC2),
          surface: Colors.white,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F4EC),
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF6E573E),
            letterSpacing: 1.2,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFB89B72), width: 1.4),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFF0E7D7)),
          ),
          margin: EdgeInsets.zero,
        ),
      ),
      home: const MainHomePage(),
    );
  }
}

class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  int currentIndex = 0;

  final GlobalKey<DietTabState> dietKey = GlobalKey<DietTabState>();
  final GlobalKey<AICoachTabState> aiKey = GlobalKey<AICoachTabState>();
  final GlobalKey<WorkoutLogTabState> workoutKey =
      GlobalKey<WorkoutLogTabState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Landmark FIT'),
      ),
      body: IndexedStack(
        index: currentIndex,
        children: [
          DietTab(key: dietKey),
          AICoachTab(key: aiKey),
          WorkoutLogTab(key: workoutKey),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEADFC9),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_rounded),
            label: '식단',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_rounded),
            label: 'AI 코치',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_rounded),
            label: '운동 기록',
          ),
        ],
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}

class DietTab extends StatefulWidget {
  const DietTab({super.key});

  @override
  State<DietTab> createState() => DietTabState();
}

class DietTabState extends State<DietTab> {
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  String gender = '남성';
  String goal = '다이어트';
  int meals = 3;

  DietResult? result;

  final List<String> carbFoods = ['흰쌀밥', '고구마', '오트밀', '바나나', '베이글/식빵'];
  final List<String> proteinFoods = ['닭가슴살', '계란흰자', '소고기 우둔', '돼지안심', '흰살생선'];
  final List<String> fatFoods = ['아몬드', '올리브오일', '달걀노른자', '아보카도', '땅콩버터 소량'];

  void calculateDiet() {
    final double? weight = double.tryParse(weightController.text.trim());
    final double? height = double.tryParse(heightController.text.trim());
    final int? age = int.tryParse(ageController.text.trim());

    if (weight == null ||
        height == null ||
        age == null ||
        weight <= 0 ||
        height <= 0 ||
        age <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('키, 체중, 나이를 올바르게 입력해줘.')),
      );
      return;
    }

    double carb;
    double protein;
    double fat;

    if (goal == '다이어트') {
      carb = weight * 3;
      protein = weight * 1.5;
      fat = weight * 0.3;
    } else if (goal == '린매스업') {
      carb = weight * 4;
      protein = weight * 1.7;
      fat = weight * 0.5;
    } else {
      carb = weight * 5;
      protein = weight * 2.0;
      fat = weight * 0.7;
    }

    final calories = carb * 4 + protein * 4 + fat * 9;

    setState(() {
      result = DietResult(
        totalCarb: carb,
        totalProtein: protein,
        totalFat: fat,
        totalCalories: calories,
        mealCount: meals,
      );
    });
  }

  void resetAll() {
    setState(() {
      heightController.clear();
      weightController.clear();
      ageController.clear();
      gender = '남성';
      goal = '다이어트';
      meals = 3;
      result = null;
    });
  }

  @override
  void dispose() {
    heightController.dispose();
    weightController.dispose();
    ageController.dispose();
    super.dispose();
  }

  int roundToNiceStep(double value, {int step = 50, int minValue = 50}) {
    final rounded = ((value / step).round()) * step;
    if (rounded < minValue) return minValue;
    return rounded;
  }

  int riceGram(double carbPerMeal) {
    final raw = carbPerMeal / 0.28;
    return roundToNiceStep(raw, step: 50, minValue: 100);
  }

  int sweetPotatoGram(double carbPerMeal) {
    final raw = carbPerMeal / 0.20;
    return roundToNiceStep(raw, step: 50, minValue: 100);
  }

  int chickenGram(double proteinPerMeal) {
    final raw = proteinPerMeal / 0.23;
    return roundToNiceStep(raw, step: 50, minValue: 100);
  }

  int eggWhiteCount(double proteinPerMeal) {
    final raw = proteinPerMeal / 3.5;
    final rounded = raw.round();
    if (rounded < 1) return 1;
    return rounded;
  }

  int almondGram(double fatPerMeal) {
    final raw = fatPerMeal / 0.50;
    return roundToNiceStep(raw, step: 5, minValue: 5);
  }

  int oliveOilGram(double fatPerMeal) {
    return roundToNiceStep(fatPerMeal, step: 5, minValue: 5);
  }

  @override
  Widget build(BuildContext context) {
    final r = result;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          children: [
            _SectionCard(
              title: '기본 정보 입력',
              child: Column(
                children: [
                  TextField(
                    controller: heightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '키 (cm)',
                      hintText: '예: 171',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '체중 (kg)',
                      hintText: '예: 62',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '나이',
                      hintText: '예: 29',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: gender,
                    decoration: const InputDecoration(labelText: '성별'),
                    items: const [
                      DropdownMenuItem(value: '남성', child: Text('남성')),
                      DropdownMenuItem(value: '여성', child: Text('여성')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          gender = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: goal,
                    decoration: const InputDecoration(labelText: '목표'),
                    items: const [
                      DropdownMenuItem(value: '다이어트', child: Text('다이어트')),
                      DropdownMenuItem(value: '린매스업', child: Text('린매스업')),
                      DropdownMenuItem(value: '벌크업', child: Text('벌크업')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          goal = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: meals,
                    decoration: const InputDecoration(labelText: '끼니 수'),
                    items: List.generate(
                      6,
                      (index) => DropdownMenuItem(
                        value: index + 2,
                        child: Text('${index + 2}끼'),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          meals = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: calculateDiet,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFB89B72),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text('식단 계산'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: resetAll,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF8B7355),
                            side: const BorderSide(color: Color(0xFFD8C7A8)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text('초기화'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: '추천 음식',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FoodGroup(title: '탄수화물 추천', foods: carbFoods),
                  const SizedBox(height: 14),
                  _FoodGroup(title: '단백질 추천', foods: proteinFoods),
                  const SizedBox(height: 14),
                  _FoodGroup(title: '지방 추천', foods: fatFoods),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (r != null) ...[
              _SectionCard(
                title: '하루 총 섭취량',
                child: Column(
                  children: [
                    _ResultRow(
                        label: '총 탄수화물',
                        value: '${r.totalCarb.toStringAsFixed(1)} g'),
                    _ResultRow(
                        label: '총 단백질',
                        value: '${r.totalProtein.toStringAsFixed(1)} g'),
                    _ResultRow(
                        label: '총 지방',
                        value: '${r.totalFat.toStringAsFixed(1)} g'),
                    _ResultRow(
                        label: '총 칼로리',
                        value: '${r.totalCalories.toStringAsFixed(0)} kcal'),
                    _ResultRow(label: '끼니 수', value: '${r.mealCount}끼'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: '끼니당 섭취량',
                child: Column(
                  children: [
                    _ResultRow(
                        label: '끼니당 탄수화물',
                        value: '${r.carbPerMeal.toStringAsFixed(1)} g'),
                    _ResultRow(
                        label: '끼니당 단백질',
                        value: '${r.proteinPerMeal.toStringAsFixed(1)} g'),
                    _ResultRow(
                        label: '끼니당 지방',
                        value: '${r.fatPerMeal.toStringAsFixed(1)} g'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: '끼니당 예시 음식량',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '탄수화물 예시',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('• 흰쌀밥 약 ${riceGram(r.carbPerMeal)} g'),
                    Text('• 고구마 약 ${sweetPotatoGram(r.carbPerMeal)} g'),
                    const SizedBox(height: 14),
                    Text(
                      '단백질 예시',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('• 닭가슴살 약 ${chickenGram(r.proteinPerMeal)} g'),
                    Text('• 계란흰자 약 ${eggWhiteCount(r.proteinPerMeal)} 개'),
                    const SizedBox(height: 14),
                    Text(
                      '지방 예시',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('• 아몬드 약 ${almondGram(r.fatPerMeal)} g'),
                    Text('• 올리브오일 약 ${oliveOilGram(r.fatPerMeal)} g'),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCF8F1),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text(
                        '예시 음식량은 보기 편하게 깔끔한 수치로 반올림해서 보여줘. 밥·고구마·닭가슴살은 50g 단위, 지방류는 5g 단위로 맞춰놨어.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AICoachTab extends StatefulWidget {
  const AICoachTab({super.key});

  @override
  State<AICoachTab> createState() => AICoachTabState();
}

class AICoachTabState extends State<AICoachTab> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<ChatMessage> messages = [
    ChatMessage(
      text: '안녕! 나는 랜드마크핏 AI 코치야.\n운동, 식단, 회원 상담 방향을 간단하게 도와줄게.',
      isUser: false,
      time: DateTime.now(),
    ),
  ];

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(ChatMessage(
        text: text,
        isUser: true,
        time: DateTime.now(),
      ));
    });

    messageController.clear();
    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 300), () {
      final reply = buildTemporaryReply(text);
      if (!mounted) return;
      setState(() {
        messages.add(ChatMessage(
          text: reply,
          isUser: false,
          time: DateTime.now(),
        ));
      });
      _scrollToBottom();
    });
  }

  String buildTemporaryReply(String userText) {
    final text = userText.toLowerCase();

    if (text.contains('식단') ||
        text.contains('다이어트') ||
        text.contains('벌크') ||
        text.contains('린매스')) {
      return '식단 상담 기준으로 보면, 지금 단계에서는 목표에 맞는 총 탄수·단백질·지방을 먼저 맞추는 게 중요해. 다음 단계에서 OpenAI API를 붙이면 더 진짜 AI 코치처럼 구체적으로 답변하게 만들 수 있어.';
    }

    if (text.contains('운동') ||
        text.contains('루틴') ||
        text.contains('가슴') ||
        text.contains('등') ||
        text.contains('하체')) {
      return '운동 피드백 기준으로 보면, 먼저 목표 부위와 현재 루틴을 같이 적어주면 더 정확하게 방향을 잡을 수 있어. 지금은 임시 응답이지만 채팅 UI와 흐름은 실제처럼 만들어둔 상태야.';
    }

    if (text.contains('회원') || text.contains('상담') || text.contains('pt')) {
      return '회원 상담 방향은 1) 목표 확인 2) 현재 습관 확인 3) 실천 가능한 식단/운동 제안 순서로 가면 좋아. 나중에 대화 저장 기능을 붙이면 회원별 상담 기록도 관리할 수 있어.';
    }

    return '지금은 임시 AI 응답 단계야. 다음 단계에서 Firebase와 OpenAI API를 연결하면 대화 저장과 실제 코치형 답변으로 확장할 수 있어.';
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: const [
                    CircleAvatar(
                      backgroundColor: Color(0xFFEADFC9),
                      child: Icon(Icons.smart_toy_rounded,
                          color: Color(0xFF8B7355)),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'AI 코치 채팅창\n지금은 기본형 UI + 임시 응답 단계',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                return Align(
                  alignment:
                      msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color:
                          msg.isUser ? const Color(0xFFD8C2A0) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: msg.isUser
                            ? const Color(0xFFD1B38B)
                            : const Color(0xFFF0E7D7),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.text,
                          style: TextStyle(
                            color: msg.isUser ? Colors.white : Colors.black87,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatTime(msg.time),
                          style: TextStyle(
                            fontSize: 11,
                            color: msg.isUser
                                ? Colors.white70
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F4EC),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => sendMessage(),
                    decoration: const InputDecoration(
                      hintText: '운동, 식단, 회원 상담 내용을 입력해줘',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: sendMessage,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFB89B72),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutLogTab extends StatefulWidget {
  const WorkoutLogTab({super.key});

  @override
  State<WorkoutLogTab> createState() => WorkoutLogTabState();
}

class WorkoutLogTabState extends State<WorkoutLogTab> {
  DateTime selectedDate = DateTime.now();

  final TextEditingController exerciseController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController repsController = TextEditingController();
  final TextEditingController setsController = TextEditingController();
  final TextEditingController memoController = TextEditingController();

  final List<WorkoutRecord> records = [];

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFB89B72),
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void addRecord() {
    final exercise = exerciseController.text.trim();
    final weight = weightController.text.trim();
    final reps = repsController.text.trim();
    final sets = setsController.text.trim();
    final memo = memoController.text.trim();

    if (exercise.isEmpty || weight.isEmpty || reps.isEmpty || sets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('운동명, 무게, 횟수, 세트는 꼭 입력해줘.')),
      );
      return;
    }

    setState(() {
      records.insert(
        0,
        WorkoutRecord(
          date: selectedDate,
          exercise: exercise,
          weight: weight,
          reps: reps,
          sets: sets,
          memo: memo,
        ),
      );
      exerciseController.clear();
      weightController.clear();
      repsController.clear();
      setsController.clear();
      memoController.clear();
    });
  }

  String formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    exerciseController.dispose();
    weightController.dispose();
    repsController.dispose();
    setsController.dispose();
    memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          children: [
            _SectionCard(
              title: '운동 기록 입력',
              child: Column(
                children: [
                  InkWell(
                    onTap: pickDate,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFF0E7D7)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 18),
                          const SizedBox(width: 10),
                          Text('날짜: ${formatDate(selectedDate)}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: exerciseController,
                    decoration: const InputDecoration(
                      labelText: '운동명',
                      hintText: '예: 인클라인 벤치프레스',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '무게 (kg)',
                      hintText: '예: 60',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: repsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '횟수',
                      hintText: '예: 12',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: setsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '세트 수',
                      hintText: '예: 4',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: memoController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: '메모',
                      hintText: '예: 마지막 세트 실패지점까지 진행',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCF8F1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      '사진 첨부: 다음 단계에서 연결 예정\n현재는 기록 구조를 먼저 잡아둔 상태야.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: addRecord,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFB89B72),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text('기록 추가'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: '기록 리스트',
              child: records.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('아직 저장된 운동 기록이 없어. 위에서 먼저 추가해줘.'),
                    )
                  : Column(
                      children: records.map((record) {
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCFAF6),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFF0E7D7)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.exercise,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text('날짜: ${formatDate(record.date)}'),
                              Text('무게: ${record.weight} kg'),
                              Text('횟수: ${record.reps} 회'),
                              Text('세트: ${record.sets} 세트'),
                              if (record.memo.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('메모: ${record.memo}'),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class DietResult {
  final double totalCarb;
  final double totalProtein;
  final double totalFat;
  final double totalCalories;
  final int mealCount;

  DietResult({
    required this.totalCarb,
    required this.totalProtein,
    required this.totalFat,
    required this.totalCalories,
    required this.mealCount,
  });

  double get carbPerMeal => totalCarb / mealCount;
  double get proteinPerMeal => totalProtein / mealCount;
  double get fatPerMeal => totalFat / mealCount;
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
  });
}

class WorkoutRecord {
  final DateTime date;
  final String exercise;
  final String weight;
  final String reps;
  final String sets;
  final String memo;

  WorkoutRecord({
    required this.date,
    required this.exercise,
    required this.weight,
    required this.reps,
    required this.sets,
    required this.memo,
  });
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF7A6247),
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;

  const _ResultRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF8B7355),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodGroup extends StatelessWidget {
  final String title;
  final List<String> foods;

  const _FoodGroup({
    required this.title,
    required this.foods,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.brown.shade700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: foods
              .map(
                (food) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF8F1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFE9DDC8)),
                  ),
                  child: Text(food),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
