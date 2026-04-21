import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ParentsPortal extends StatelessWidget {
  const ParentsPortal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.grey[300],
                          // Image.network('profile_image_url')
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Portal',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1D1B1E),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF705D00),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.menu, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),

              // Hero Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Text(
                      "Leo's\nLinguistic\nOdyssey",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF52452A),
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 16,
                          color: const Color(0xFF49454E),
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(text: 'Tracking progress across '),
                          TextSpan(
                            text: '11 woven languages.',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0077B6)),
                          ),
                          const TextSpan(text: ' Leo is currently exploring the roots of Portuguese and Swahili.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildGradientButton('Share Progress', Icons.share),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Time Spent Card
              _buildTimeSpentCard(),

              // Daily Limits Card
              _buildDailyLimitsCard(),

              // Lessons Completed Card
              _buildLessonsCompletedCard(),

              // Vocabulary Mastered Card
              _buildVocabularyMasteredCard(),

              // Active Threads Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active Threads',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1D1B1E),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildThreadCard('Portuguese', 0.8, 'Expert', '224 Words', Colors.green),
                    _buildThreadCard('Swahili', 0.4, 'Intermediate', '155 Words', Colors.orange),
                    _buildThreadCard('French', 0.2, 'Beginner', '42 Words', Colors.blue),
                    const SizedBox(height: 12),
                    _buildAddThreadButton(),
                  ],
                ),
              ),
              const SizedBox(height: 100), // Space for bottom nav
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildGradientButton(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF735D01), Color(0xFFE9C849)],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSpentCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Time Spent',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Weekly Learning Immersion',
                    style: GoogleFonts.beVietnamPro(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '12.4h',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF705D00),
                    ),
                  ),
                  Text(
                    '+1.2% VS LAST WEEK',
                    style: GoogleFonts.beVietnamPro(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Bar Chart Placeholder
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBar(0.4),
              _buildBar(0.6),
              _buildBar(0.3),
              _buildBar(1.0, isHighlighted: true),
              _buildBar(0.5),
              _buildBar(0.7),
              _buildBar(0.4),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']
                .map((d) => Text(d, style: GoogleFonts.beVietnamPro(fontSize: 10, color: Colors.grey)))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double heightFactor, {bool isHighlighted = false}) {
    return Container(
      width: 32,
      height: 100 * heightFactor,
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFF705D00) : const Color(0xFFF1E9DB),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Widget _buildDailyLimitsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E4),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: Color(0xFF705D00)),
              const SizedBox(width: 8),
              Text(
                'Daily Limits',
                style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildLimitRow('LEARNING WINDOW', '45 Minutes', icon: Icons.edit),
          const SizedBox(height: 12),
          _buildLimitRow('WEEKEND BONUS', '+20 Minutes', isToggle: true),
          const SizedBox(height: 16),
          Text(
            'Limits help maintain a healthy cognitive balance for young weavers.',
            style: GoogleFonts.beVietnamPro(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitRow(String title, String value, {IconData? icon, bool isToggle = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey)),
              Text(value, style: GoogleFonts.beVietnamPro(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          if (isToggle)
            Switch(value: true, onChanged: (_) {}, activeColor: Colors.green)
          else if (icon != null)
            Icon(icon, size: 18, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildLessonsCompletedCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF1E9DB).withOpacity(0.5),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: 0.75,
                    strokeWidth: 10,
                    color: Color(0xFF0077B6),
                    backgroundColor: Colors.white,
                  ),
                ),
                Text(
                  '75%',
                  style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Lessons Completed',
            style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            "Leo has finished 42 out of 56 threads in the 'Cultural Beginnings' loom.",
            textAlign: TextAlign.center,
            style: GoogleFonts.beVietnamPro(fontSize: 14, color: Colors.grey[700]),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTag('Portuguese 12', Colors.blue[100]!),
              const SizedBox(width: 8),
              _buildTag('Swahili 8', Colors.green[100]!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: GoogleFonts.beVietnamPro(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildVocabularyMasteredCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF005F8E),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          // Wave pattern placeholder
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(Icons.waves, size: 100, color: Colors.white.withOpacity(0.2)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vocabulary Mastered',
                style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '842',
                    style: GoogleFonts.plusJakartaSans(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Words',
                    style: GoogleFonts.beVietnamPro(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _buildLangCircle('PT', Colors.yellow),
                  _buildLangCircle('SW', Colors.green),
                  _buildLangCircle('FR', Colors.blue),
                  _buildLangCircle('+2', Colors.white30),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLangCircle(String text, Color color) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildThreadCard(String name, double progress, String level, String words, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(radius: 12, backgroundColor: Colors.grey[200]), // Flag placeholder
              const SizedBox(width: 12),
              Text(name, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[100],
            color: const Color(0xFF705D00),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(level, style: GoogleFonts.beVietnamPro(fontSize: 10, color: Colors.grey)),
              Text(words, style: GoogleFonts.beVietnamPro(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddThreadButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid), // Should be dashed
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.add_circle_outline, color: Colors.grey),
          const SizedBox(height: 4),
          Text('Add New Language', style: GoogleFonts.beVietnamPro(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 80,
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.auto_awesome_mosaic_outlined, 'LOOM'),
          _buildNavItem(Icons.book_outlined, 'LIBRARY'),
          _buildNavItem(Icons.bar_chart_outlined, 'PROGRESS'),
          _buildNavItem(Icons.person_pin_outlined, 'PORTAL', isSelected: true),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, {bool isSelected = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isSelected)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Color(0xFF705D00), shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 24),
          )
        else
          Icon(icon, color: Colors.grey, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 8,
            fontWeight: FontWeight.w900,
            color: isSelected ? const Color(0xFF705D00) : Colors.grey,
          ),
        ),
      ],
    );
  }
}
