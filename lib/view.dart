import 'dart:convert';
import 'dart:ui_web' as ui; 
import 'dart:html' as html; 
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

class PremiumPlayerPage extends StatefulWidget {
  final Map item;
  const PremiumPlayerPage({super.key, required this.item});

  @override
  State<PremiumPlayerPage> createState() => _PremiumPlayerPageState();
}

class _PremiumPlayerPageState extends State<PremiumPlayerPage> {
  int selectedSeason = 1;
  int selectedEpisode = 1;
  String currentServer = 'VidFast';
  bool isLoadingDetails = true;
  
  int totalSeasons = 1;
  Map<int, int> seasonEpisodeCounts = {}; 
  List<int> episodesInSelectedSeason = [1];

  final String apiKey = "f9dd9eafb83acfdeb6a661aa645b7b9e";
  final Map<String, String> servers = {
    'VidFast': 'https://vidfast.pro',
    'VidSrc': 'https://vidsrc.to/embed',
    'AutoEmbed': 'https://player.autoembed.cc/embed',
  };

  @override
  void initState() {
    super.initState();
    _fetchFullDetails();
  }

  Future<void> _fetchFullDetails() async {
    if (widget.item['media_type'] != 'tv') {
      setState(() => isLoadingDetails = false);
      return;
    }
    try {
      final response = await http.get(Uri.parse("https://api.themoviedb.org/3/tv/${widget.item['id']}?api_key=$apiKey"));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        Map<int, int> counts = {};
        for (var s in data['seasons']) {
          counts[s['season_number']] = s['episode_count'];
        }
        setState(() {
          seasonEpisodeCounts = counts;
          totalSeasons = data['number_of_seasons'] ?? 1;
          int initialCount = counts[1] ?? (counts[0] ?? 1); 
          episodesInSelectedSeason = List.generate(initialCount, (i) => i + 1);
          isLoadingDetails = false;
        });
      }
    } catch (e) {
      setState(() => isLoadingDetails = false);
    }
  }

  Widget _buildWebPlayer() {
    final id = widget.item['id'];
    final isTV = widget.item['media_type'] == 'tv';
    String finalUrl = "";

    if (currentServer == 'VidFast') {
      finalUrl = isTV ? "${servers['VidFast']}/tv/$id/$selectedSeason/$selectedEpisode" : "${servers['VidFast']}/movie/$id";
    } else if (currentServer == 'VidSrc') {
      finalUrl = isTV ? "${servers['VidSrc']}/tv/$id/$selectedSeason/$selectedEpisode" : "${servers['VidSrc']}/movie/$id";
    } else {
      finalUrl = isTV ? "${servers['SuperEmbed']}?video_id=$id&tmdb=1&s=$selectedSeason&e=$selectedEpisode" : "${servers['SuperEmbed']}?video_id=$id&tmdb=1";
    }

    final String viewID = 'v-player-${currentServer}-$selectedSeason-$selectedEpisode';
    ui.platformViewRegistry.registerViewFactory(viewID, (int viewId) => 
      html.IFrameElement()
        ..src = finalUrl
        ..style.border = 'none'
        ..width = '100%'
        ..height = '100%'
        ..allowFullscreen = true
        ..setAttribute('allow', 'autoplay; fullscreen; picture-in-picture; encrypted-media'));

    return HtmlElementView(viewType: viewID);
  }

  @override
  Widget build(BuildContext context) {
    final isTV = widget.item['media_type'] == 'tv';
    final title = (isTV ? widget.item['name'] : widget.item['title']) ?? 'SYSTEM_ERR';

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      body: CustomScrollView(
        
        slivers: [
          _buildHeroHeader(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildHeaderInfo(title),
                  const SizedBox(height: 25),
                  
                  // PLAYER
                  _buildPlayerStage(child: _buildWebPlayer()),
                  
                  // SERVER SELECTOR (Flat tabs, no dropdown)
                  _buildServerTabs(),
                  
                  if (isTV && !isLoadingDetails) ...[
                    const SizedBox(height: 30),
                    _buildSeasonNavigator(),
                    const SizedBox(height: 20),
                    _buildEpisodeGrid(),
                  ],
                  
                  const SizedBox(height: 40),
                  _buildDataSummary(),
                  const SizedBox(height: 100),
        Center(child: _buildCodegenFooter())

                ],
              ),
            ),
          ),
          
        ],
      ),
    );
  }


  Widget _buildHeroHeader() {
    final path = widget.item['backdrop_path'] ?? widget.item['poster_path'];
    return SliverAppBar(
      expandedHeight: 250,
      backgroundColor: Colors.black,
      leading: const BackButton(color: Colors.greenAccent),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network("https://image.tmdb.org/t/p/w1280$path", fit: BoxFit.cover),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xFF020202)]))),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("STATION_LINK_ESTABLISHED", style: GoogleFonts.shareTechMono(color: Colors.greenAccent, fontSize: 10, letterSpacing: 2)),
        Text(title.toUpperCase(), style: GoogleFonts.orbitron(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _buildPlayerStage({required Widget child}) {
    return Container(
      height: 500,
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: Colors.white10),
        boxShadow: [BoxShadow(color: Colors.greenAccent.withOpacity(0.05), blurRadius: 20)],
      ),
      child: child,
    );
  }

  Widget _buildServerTabs() {
    return Container(
      height: 45,
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10))),
      child: Row(
        children: servers.keys.map((name) {
          bool active = currentServer == name;
          return Expanded(
            child: InkWell(
              onTap: () => setState(() => currentServer = name),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: active ? Colors.greenAccent : Colors.transparent, width: 2))),
                child: Text(name, style: GoogleFonts.shareTechMono(color: active ? Colors.white : Colors.white24, fontSize: 11, letterSpacing: 1.5)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSeasonNavigator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("// SELECT_SEASON", style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10)),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: totalSeasons,
            itemBuilder: (context, index) {
              int sNum = index + 1;
              bool active = selectedSeason == sNum;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedSeason = sNum;
                    selectedEpisode = 1;
                    int count = seasonEpisodeCounts[selectedSeason] ?? 1;
                    episodesInSelectedSeason = List.generate(count, (i) => i + 1);
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: active ? Colors.greenAccent : Colors.transparent,
                    border: Border.all(color: active ? Colors.greenAccent : Colors.white10),
                  ),
                  alignment: Alignment.center,
                  child: Text("S$sNum", style: GoogleFonts.shareTechMono(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEpisodeGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("// SELECT_EPISODE", style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: episodesInSelectedSeason.map((eNum) {
            bool active = selectedEpisode == eNum;
            return GestureDetector(
              onTap: () => setState(() => selectedEpisode = eNum),
              child: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: active ? Colors.white.withOpacity(0.1) : Colors.transparent,
                  border: Border.all(color: active ? Colors.greenAccent : Colors.white10),
                ),
                alignment: Alignment.center,
                child: Text("$eNum", style: GoogleFonts.shareTechMono(color: active ? Colors.greenAccent : Colors.white60, fontSize: 12)),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDataSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("// LOG_ENTRY", style: GoogleFonts.shareTechMono(color: Colors.greenAccent.withOpacity(0.5), fontSize: 11)),
        const SizedBox(height: 10),
        Text(widget.item['overview'] ?? "EMPTY_DATA", style: GoogleFonts.oxanium(color: Colors.white70, fontSize: 15, height: 1.6)),
      ],
    );
  }
}

Widget _buildCodegenFooter() {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
    decoration: BoxDecoration(
      color: Colors.black,
      border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
    ),
    child: Column(
      children: [
        // The Branding
        Text("DEVELOPED_BY", 
          style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 9, letterSpacing: 4)),
        const SizedBox(height: 8),
        Text("CODEGENLK", 
          style: GoogleFonts.orbitron(
            color: Colors.greenAccent, 
            fontSize: 16, 
            fontWeight: FontWeight.bold,
            letterSpacing: 8
          )
        ),
        
        const SizedBox(height: 25),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.greenAccent.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Text("// SYSTEM_INTEGRITY_LOG", 
                style: GoogleFonts.shareTechMono(color: Colors.greenAccent, fontSize: 10)),
              const SizedBox(height: 8),
              Text(
                "THIS IS A NON-PROFIT OPEN-SOURCE TECH DEMONSTRATION. "
                "WE DO NOT HOST FILES OR RUN ADS. IF YOU ENJOY THE ART, "
                "PLEASE SUPPORT THE ORIGINAL CREATORS THROUGH OFFICIAL CHANNELS.",
                textAlign: TextAlign.center,
                style: GoogleFonts.shareTechMono(
                  color: Colors.white38, 
                  fontSize: 9, 
                  height: 1.5
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        InkWell(
          onTap: () {
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.code, color: Colors.white24, size: 14),
              const SizedBox(width: 8),
              Text("ACCESS_SOURCE_ON_GITHUB", 
                style: GoogleFonts.shareTechMono(
                  color: Colors.white24, 
                  fontSize: 10, 
                  decoration: TextDecoration.underline
                )
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 15),
        Text("V3.0.1", 
          style: GoogleFonts.shareTechMono(color: Colors.white10, fontSize: 8)),
      ],
    ),
  );
}