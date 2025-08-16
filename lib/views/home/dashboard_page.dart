import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_media_app/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool fb = false;
  bool insta = false;
  bool yt = false;
  bool wa = false;
  String? uid;

  bool get allDone => fb && insta && yt && wa;

  @override
  void initState() {
    super.initState();
    _initUser();
  }

  Future<void> _initUser() async {
    final prefs = await SharedPreferences.getInstance();
    uid = prefs.getString('current_uid');
    if (uid == null) return;

    await _checkIfAlreadyCompleted();
    await _loadFollowedStatus();
  }

  Future<void> _checkIfAlreadyCompleted() async {
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool('hasFollowedAll_$uid') ?? false;
    if (completed && mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  Future<void> _loadFollowedStatus() async {
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      fb = prefs.getBool('followed_fb_$uid') ?? false;
      insta = prefs.getBool('followed_insta_$uid') ?? false;
      yt = prefs.getBool('followed_yt_$uid') ?? false;
      wa = prefs.getBool('followed_wa_$uid') ?? false;
    });
  }

  Future<void> _saveFollowStatus(String platformKey, bool value) async {
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$platformKey\_$uid', value);

    if (allDone) {
      await prefs.setBool('hasFollowedAll_$uid', true);
    }
  }

  Future<void> _saveAndContinue() async {
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasFollowedAll_$uid', true);
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  Future<void> _launchLink(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch $url')),
      );
    }
  }

  Widget buildCard({
    required String image,
    required String title,
    required String subtitle,
    required String followUrl,
    required bool isDone,
    required VoidCallback onDone,
    required String followText,
    required String doneText,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Image.asset(image, width: 36, height: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    await _launchLink(followUrl);
                    onDone();
                    setState(() {});
                  },
                  icon: const Icon(Icons.person_add_alt_1, size: 16),
                  label: Text(followText, style: const TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: Colors.black26),
                    minimumSize: const Size(120, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                SizedBox(
                  width: 120,
                  height: 36,
                  child: isDone
                      ? Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: const LinearGradient(
                              colors: [AppColors.blue, AppColors.gradientEnd],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              doneText,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: onDone,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(110, 36),
                            backgroundColor: Colors.grey[300],
                            foregroundColor: AppColors.textPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: Text(doneText, style: const TextStyle(fontSize: 13)),
                        ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int count = [fb, insta, yt, wa].where((e) => e).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(child: Image.asset('lib/assets/logo.png', width: 90, height: 90)),
            const SizedBox(height: 12),
            const Text("Welcome to", style: TextStyle(fontSize: 24, color: AppColors.blue, fontWeight: FontWeight.bold)),
            const Text("PulsePost!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.blue)),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                "To get started, please follow us on the platforms below. "
                "This helps you stay informed and get priority in tasks.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text("Progress", style: TextStyle(fontSize: 13)),
                      const Spacer(),
                      Text("$count/4", style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: count / 4,
                      backgroundColor: AppColors.progressBackground,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  buildCard(
                    image: 'lib/assets/facebook.png',
                    title: 'Facebook',
                    subtitle: 'Follow us on Facebook',
                    followUrl: 'https://www.facebook.com/433',
                    isDone: fb,
                    onDone: () async {
                      setState(() => fb = true);
                      await _saveFollowStatus('followed_fb', true);
                    },
                    followText: 'Follow',
                    doneText: "I've Followed",
                  ),
                  buildCard(
                    image: 'lib/assets/instagram.png',
                    title: 'Instagram',
                    subtitle: 'Follow us on Instagram',
                    followUrl: 'https://www.instagram.com/433/',
                    isDone: insta,
                    onDone: () async {
                      setState(() => insta = true);
                      await _saveFollowStatus('followed_insta', true);
                    },
                    followText: 'Follow',
                    doneText: "I've Followed",
                  ),
                  buildCard(
                    image: 'lib/assets/youtube.png',
                    title: 'YouTube',
                    subtitle: 'Subscribe to our YouTube',
                    followUrl: 'https://www.youtube.com/@433',
                    isDone: yt,
                    onDone: () async {
                      setState(() => yt = true);
                      await _saveFollowStatus('followed_yt', true);
                    },
                    followText: 'Subscribe',
                    doneText: "I've Subscribed",
                  ),
                  buildCard(
                    image: 'lib/assets/whatsapp.png',
                    title: 'WhatsApp',
                    subtitle: 'Join our WhatsApp Broadcast',
                    followUrl: 'https://whatsapp.com/channel/0029VaivAoX4Y9llBm8rog01',
                    isDone: wa,
                    onDone: () async {
                      setState(() => wa = true);
                      await _saveFollowStatus('followed_wa', true);
                    },
                    followText: 'Join',
                    doneText: "I've Joined",
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (!allDone)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        "Please follow all platforms above to unlock access",
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ),
                  ElevatedButton(
                    onPressed: allDone ? _saveAndContinue : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: allDone ? AppColors.primary : AppColors.buttonDisabled,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Complete all follows to continue",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
