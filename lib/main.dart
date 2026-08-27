import 'package:flutter/material.dart';
import 'package:appcontato/lista_contatos_page.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Meus Contatos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.greenAccent),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
        ),
        primarySwatch: Colors.lightBlue,
        useMaterial3: true,
      ),
      home: MeusContatos(),
    ),
  );
}
