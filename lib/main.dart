import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        useMaterial3: true,
        fontFamily: 'sans-serif',
        scaffoldBackgroundColor: const Color(0xFFF8F3EA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD8C3A5),
          brightness: Brightness.light,
          primary: const Color(0xFFB89B7A),
          secondary: const Color(0xFFE8D8C4),
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F3EA),
          foregroundColor: Color(0xFF4E4035),
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFDFBF7),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE6D8C8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE6D8C8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFB89B7A), width: 1.4),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  late final List<Widget> _pages = const [
    DietPage(),
    AICoachPage(),
    WorkoutRecordPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Landmark FIT',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEEDFCF),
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
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class DietPage extends StatefulWidget {
  const DietPage({super.key});

  @override
  State<DietPage> createState() => _DietPageState();
}

class _DietPageState extends State<DietPage> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  String _selectedGender = '남성';
  String _selectedGoal = '다이어트';
  int _mealCount = 3;

  double? carbs;
  double? protein;
  double? fat;
  double? calories;

  double? mealCarbs;
  double? mealProtein;
  double? mealFat;

  final List<String> carbFoods = ['흰쌀밥', '고구마', '오트밀', '바나나', '베이글/식빵'];
  final List<String> proteinFoods = ['닭가슴살', '계란흰자', '소고기 우둔', '돼지안심', '흰살생선'];
  final List<String> fatFoods = ['아몬드', '올리브오일', '달걀노른자', '아보카도', '땅콩버터 소량'];

  void _calculateDiet() {
    final double weight = double.tryParse(_weightController.text) ?? 0;

    if (weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('체중을 먼저 입력해줘.')),
      );
      return;
    }

    double c = 0;
    double p = 0;
    double f = 0;

    if (_selectedGoal == '다이어트') {
      c = weight * 3;
      p = weight * 1.5;
      f = weight * 0.3;
    } else if (_selectedGoal == '린매스업') {
      c = weight * 4;
      p = weight * 1.7;
      f = weight * 0.5;
    } else if (_selectedGoal == '벌크업') {
      c = weight * 5;
      p = weight * 2.0;
      f = weight * 0.7;
    }

    final double totalKcal = (c * 4) + (p * 4) + (f * 9);

    setState(() {
      carbs = c;
      protein = p;
      fat = f;
      calories = totalKcal;
      mealCarbs = c / _mealCount;
      mealProtein = p / _mealCount;
      mealFat = f / _mealCount;
    });
  }

  void _resetAll() {
    setState(() {
      _heightController.clear();
      _weightController.clear();
      _ageController.clear();
      _selectedGender = '남성';
      _selectedGoal = '다이어트';
      _mealCount = 3;
      carbs = null;
      protein = null;
      fat = null;
      calories = null;
      mealCarbs = null;
      mealProtein = null;
      mealFat = null;
    });
  }

  int _roundTo50(double value) {
    return ((value / 50).round()) * 50;
  }

  int _roundTo5(double value) {
    return ((value / 5).round()) * 5;
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: Color(0xFF4E4035),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required Widget child}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: child,
      ),
    );
  }

  Widget _buildMacroTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F5EF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF7A6A5A),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF4E4035),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7EFE4),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF5A4A3A),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int riceGram = mealCarbs == null ? 0 : _roundTo50(mealCarbs! * 3);
    final int sweetPotatoGram =
        mealCarbs == null ? 0 : _roundTo50(mealCarbs! * 4);
    final int chickenGram =
        mealProtein == null ? 0 : _roundTo50(mealProtein! * 5);
    final int almondGram = mealFat == null ? 0 : _roundTo5(mealFat! * 1.2);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildInfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('기본 정보 입력'),
                const SizedBox(height: 4),
                TextField(
                  controller: _heightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: '키(cm)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: '체중(kg)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: '나이'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: const InputDecoration(labelText: '성별'),
                  items: const [
                    DropdownMenuItem(value: '남성', child: Text('남성')),
                    DropdownMenuItem(value: '여성', child: Text('여성')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value ?? '남성';
                    });
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedGoal,
                  decoration: const InputDecoration(labelText: '목표'),
                  items: const [
                    DropdownMenuItem(value: '다이어트', child: Text('다이어트')),
                    DropdownMenuItem(value: '린매스업', child: Text('린매스업')),
                    DropdownMenuItem(value: '벌크업', child: Text('벌크업')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedGoal = value ?? '다이어트';
                    });
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _mealCount,
                  decoration: const InputDecoration(labelText: '끼니 수'),
                  items: const [
                    DropdownMenuItem(value: 2, child: Text('2끼')),
                    DropdownMenuItem(value: 3, child: Text('3끼')),
                    DropdownMenuItem(value: 4, child: Text('4끼')),
                    DropdownMenuItem(value: 5, child: Text('5끼')),
                    DropdownMenuItem(value: 6, child: Text('6끼')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _mealCount = value ?? 3;
                    });
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFB89B7A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _calculateDiet,
                        child: const Text('식단 계산'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF7A624A),
                          side: const BorderSide(color: Color(0xFFD8C3A5)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _resetAll,
                        child: const Text('초기화'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (carbs != null &&
              protein != null &&
              fat != null &&
              calories != null) ...[
            _buildInfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('하루 총 섭취량'),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.8,
                    children: [
                      _buildMacroTile('탄수화물', '${carbs!.toStringAsFixed(1)}g'),
                      _buildMacroTile('단백질', '${protein!.toStringAsFixed(1)}g'),
                      _buildMacroTile('지방', '${fat!.toStringAsFixed(1)}g'),
                      _buildMacroTile(
                          '칼로리', '${calories!.toStringAsFixed(0)}kcal'),
                    ],
                  ),
                ],
              ),
            ),
            _buildInfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('끼니당 섭취량'),
                  Text(
                    '하루 $_mealCount끼 기준',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF7A6A5A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.2,
                    children: [
                      _buildMacroTile(
                          '탄수', '${mealCarbs!.toStringAsFixed(1)}g'),
                      _buildMacroTile(
                          '단백질', '${mealProtein!.toStringAsFixed(1)}g'),
                      _buildMacroTile('지방', '${mealFat!.toStringAsFixed(1)}g'),
                    ],
                  ),
                ],
              ),
            ),
            _buildInfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('추천 음식'),
                  const SizedBox(height: 8),
                  const Text(
                    '탄수화물',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: carbFoods.map(_buildFoodChip).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '단백질',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: proteinFoods.map(_buildFoodChip).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '지방',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: fatFoods.map(_buildFoodChip).toList(),
                  ),
                ],
              ),
            ),
            _buildInfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('끼니당 예시 음식량'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F5EF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('흰쌀밥 약 ${riceGram}g'),
                        const SizedBox(height: 6),
                        Text('고구마 약 ${sweetPotatoGram}g'),
                        const SizedBox(height: 6),
                        Text('닭가슴살 약 ${chickenGram}g'),
                        const SizedBox(height: 6),
                        Text('지방류 약 ${almondGram}g'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String role;
  final String text;

  ChatMessage({
    required this.role,
    required this.text,
  });

  Map<String, dynamic> toMap() {
    return {
      'role': role,
      'text': text,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      role: map['role'] ?? 'ai',
      text: map['text'] ?? '',
    );
  }
}

class AICoachPage extends StatefulWidget {
  const AICoachPage({super.key});

  @override
  State<AICoachPage> createState() => _AICoachPageState();
}

class _AICoachPageState extends State<AICoachPage> {
  static const String _chatStorageKey = 'ai_chat_messages';

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedList = prefs.getStringList(_chatStorageKey) ?? [];

    if (savedList.isEmpty) {
      _messages = [
        ChatMessage(
          role: 'ai',
          text: '안녕! 나는 랜드마크핏 AI 코치야.\n운동, 식단, 습관에 대해 편하게 물어봐.',
        ),
      ];
      await _saveMessages();
    } else {
      _messages = savedList
          .map((item) => ChatMessage.fromMap(jsonDecode(item)))
          .toList();
    }

    setState(() {
      _isLoading = false;
    });

    _scrollToBottom();
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedList =
        _messages.map((message) => jsonEncode(message.toMap())).toList();
    await prefs.setStringList(_chatStorageKey, encodedList);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(role: 'user', text: text));
      _messages.add(
        ChatMessage(
          role: 'ai',
          text: '지금은 임시 응답이야.\n나중에 OpenAI API를 연결하면 진짜 AI 답변으로 바뀔 거야.',
        ),
      );
    });

    _messageController.clear();
    await _saveMessages();
    _scrollToBottom();
  }

  Future<void> _clearChat() async {
    setState(() {
      _messages = [
        ChatMessage(
          role: 'ai',
          text: '안녕! 나는 랜드마크핏 AI 코치야.\n운동, 식단, 습관에 대해 편하게 물어봐.',
        ),
      ];
    });

    await _saveMessages();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('채팅을 초기화했어.')),
    );

    _scrollToBottom();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.role == 'user';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFFDCC5A7) : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          msg.text,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF3F342C),
            height: 1.4,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'AI 코치 채팅',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4E4035),
                  ),
                ),
              ),
              TextButton(
                onPressed: _clearChat,
                child: const Text('채팅 초기화'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              return _buildMessageBubble(_messages[index]);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          color: const Color(0xFFF8F3EA),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: '메시지를 입력해줘',
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB89B7A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: _sendMessage,
                child: const Text('전송'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class WorkoutRecord {
  final String date;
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

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'exercise': exercise,
      'weight': weight,
      'reps': reps,
      'sets': sets,
      'memo': memo,
    };
  }

  factory WorkoutRecord.fromMap(Map<String, dynamic> map) {
    return WorkoutRecord(
      date: map['date'] ?? '',
      exercise: map['exercise'] ?? '',
      weight: map['weight'] ?? '',
      reps: map['reps'] ?? '',
      sets: map['sets'] ?? '',
      memo: map['memo'] ?? '',
    );
  }
}

class WorkoutRecordPage extends StatefulWidget {
  const WorkoutRecordPage({super.key});

  @override
  State<WorkoutRecordPage> createState() => _WorkoutRecordPageState();
}

class _WorkoutRecordPageState extends State<WorkoutRecordPage> {
  static const String _storageKey = 'workout_records';

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _exerciseController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _repsController = TextEditingController();
  final TextEditingController _setsController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  List<WorkoutRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedList = prefs.getStringList(_storageKey) ?? [];

    final loaded = savedList
        .map((item) => WorkoutRecord.fromMap(jsonDecode(item)))
        .toList();

    setState(() {
      _records = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encodedList =
        _records.map((record) => jsonEncode(record.toMap())).toList();
    await prefs.setStringList(_storageKey, encodedList);
  }

  Future<void> _addRecord() async {
    final date = _dateController.text.trim();
    final exercise = _exerciseController.text.trim();
    final weight = _weightController.text.trim();
    final reps = _repsController.text.trim();
    final sets = _setsController.text.trim();
    final memo = _memoController.text.trim();

    if (date.isEmpty ||
        exercise.isEmpty ||
        weight.isEmpty ||
        reps.isEmpty ||
        sets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('날짜, 운동명, 무게, 횟수, 세트는 꼭 입력해줘.')),
      );
      return;
    }

    final newRecord = WorkoutRecord(
      date: date,
      exercise: exercise,
      weight: weight,
      reps: reps,
      sets: sets,
      memo: memo,
    );

    setState(() {
      _records.insert(0, newRecord);
      _dateController.clear();
      _exerciseController.clear();
      _weightController.clear();
      _repsController.clear();
      _setsController.clear();
      _memoController.clear();
    });

    await _saveRecords();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('운동 기록이 저장됐어.')),
    );
  }

  Future<void> _deleteRecord(int index) async {
    setState(() {
      _records.removeAt(index);
    });
    await _saveRecords();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('기록을 삭제했어.')),
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    _exerciseController.dispose();
    _weightController.dispose();
    _repsController.dispose();
    _setsController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Widget _buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '운동 기록 입력',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF4E4035),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildField('날짜 (예: 2026-03-17)', _dateController),
                        _buildField('운동명', _exerciseController),
                        _buildField('무게 (kg)', _weightController),
                        _buildField('횟수', _repsController),
                        _buildField('세트', _setsController),
                        _buildField('메모', _memoController),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFB89B7A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: _addRecord,
                            child: const Text('기록 추가'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (_records.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: const [
                          Icon(
                            Icons.note_alt_outlined,
                            size: 36,
                            color: Color(0xFFB89B7A),
                          ),
                          SizedBox(height: 10),
                          Text(
                            '아직 저장된 운동 기록이 없어.',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '위에서 기록을 추가해봐.',
                            style: TextStyle(color: Color(0xFF7A6A5A)),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    itemCount: _records.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final record = _records[index];

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      record.exercise,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF4E4035),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('날짜: ${record.date}'),
                                    Text('무게: ${record.weight}kg'),
                                    Text('횟수: ${record.reps}회'),
                                    Text('세트: ${record.sets}세트'),
                                    if (record.memo.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text('메모: ${record.memo}'),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _deleteRecord(index),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
  }
}
