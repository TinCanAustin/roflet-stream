import 'package:flutter/material.dart';

class SongCard extends StatelessWidget {
  final String name;
  final String artist;
  final String thumbnail;

  const new({super.key, required this.name, required this.artist, required this.thumbnail});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){},
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    thumbnail,
                    height: 65,
                    width: 65,
                  ),
                ),
                SizedBox(width: 10,),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20
                      ),
                    ),
                    Text(
                      artist,
                      style: TextStyle(
                        color: Colors.grey
                      ),
                    )
                  ],
                )
              ],
            ),
            IconButton(
              onPressed: (){}, 
              icon: Icon(
                Icons.more_horiz,
                color: Colors.white,
              )
            )
          ],
        ),
      ),
    );
  }
}