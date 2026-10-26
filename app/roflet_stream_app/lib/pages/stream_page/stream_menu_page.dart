import 'package:flutter/material.dart';
import 'package:roflet_stream_app/api/api.dart';
import 'package:roflet_stream_app/componenets/soundCard.dart';

class StreamMenu extends StatefulWidget {
  const new({super.key});

  @override
  State<StreamMenu> createState() => _StreamMenuState();
}

class _StreamMenuState extends State<StreamMenu> {
  List<Color> primaryColors = <Color>[
    Color(0xff252525),
    Color(0xff29242D),
    Color(0xff2C2335),
    Color(0xff30233E),
    Color(0xff342246),
    Color(0xff37214E),
    Color.fromARGB(255, 78, 40, 117)
  ];

  Future<List?> getSongs() async{
    List? something = await stream.getSongs();
    print(something);
    return something;
  }

  @override
  void initState(){
    super.initState();
    getSongs();
  }

  // FlexibleSpaceBar(
    //   background: Image.asset(
    //     "assets/miku.png",
    //     fit: BoxFit.fill,
    //     width: _screenweight, 
    //   ),
    //   title: Text(
    //     "Roflet Streams",
    //     style: TextStyle(
    //       color: Colors.white
    //     ),
    //   ),
    //   titlePadding: EdgeInsets.only(left: 10, bottom: 16),
    //   centerTitle: true,
    // ),

  @override
  Widget build(BuildContext context) {
    double screenheight = MediaQuery.sizeOf(context).height;
    double screenweight = MediaQuery.sizeOf(context).width;

    return Container(
      width: screenweight,
      height: screenheight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment(0.8, 1),
          colors: primaryColors,
        )
      ),
      child: FutureBuilder(
        future: getSongs(),
        builder:(context, snapshot) {
          if(snapshot.connectionState == ConnectionState.done){
            if(snapshot.data != null){
              return Scaffold(
                backgroundColor: Colors.transparent,
                body: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      backgroundColor: Colors.transparent,
                      automaticallyImplyLeading: false,
                      expandedHeight: 300,
                      pinned: true,
                      flexibleSpace: LayoutBuilder(
                        builder: ((context, constraints){
                          final topPad = MediaQuery.of(context).padding.top;
                          final minH = kToolbarHeight + topPad;
                          final maxH = 300 + topPad;
                          final t = ((constraints.maxHeight - minH) / (maxH - minH)).clamp(0.0, 1.0);
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              Opacity(
                                opacity: t,
                                child: Image.asset(
                                  "assets/miku.png",
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 16 * t + 14 * (1-t),
                                child: Align(
                                  alignment: Alignment.lerp(Alignment.center, Alignment.centerLeft, t)!,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      "Roflet Streams",
                                      style: TextStyle(
                                        fontSize: 20 + 8 * t,
                                        color: Colors.white
                                      ),
                                    )
                                  ),
                                ),
                              ),
                              Positioned(
                                top: topPad,
                                right: 4,
                                height: kToolbarHeight,
                                child: IgnorePointer(
                                  ignoring: t > 0.1,
                                  child: IconButton(
                                    icon: Icon(Icons.settings),
                                    onPressed: (){},
                                    color: Colors.white,
                                  )
                                ),
                              )
                            ],
                          );
                        }),
                      )
                    ),
                    SliverToBoxAdapter(
                      child: Column(
                        children: List.generate(snapshot.data!.length, (i){
                          return SongCard(
                            name: snapshot.data![i]["name"],
                            artist: snapshot.data![i]["artist"],
                            thumbnail: snapshot.data![i]["thumbnail_link"],
                          );
                        }),
                      )
                    )
                  ],
                ),
              );
            }else{
              return Placeholder();
            }
          }else{
            return CircularProgressIndicator();
          }
        },
      ),
    );
  }
}