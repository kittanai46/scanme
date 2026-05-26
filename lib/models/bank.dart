import 'package:flutter/material.dart';

class Bank {
  final String id;
  final String name;
  final String nameTh;
  final String shortName;
  final Color color;
  final String logoAsset;

  const Bank({
    required this.id,
    required this.name,
    required this.nameTh,
    required this.shortName,
    required this.color,
    required this.logoAsset,
  });

  static const List<Bank> thaiBanks = [
    Bank(
      id: 'scb',
      name: 'Siam Commercial Bank',
      nameTh: 'ไทยพาณิชย์',
      shortName: 'SCB',
      color: Color(0xFF4E2E7F),
      logoAsset: 'asset/bank_icon/scb.png',
    ),
    Bank(
      id: 'kbank',
      name: 'Kasikorn Bank',
      nameTh: 'กสิกรไทย',
      shortName: 'KBANK',
      color: Color(0xFF138F2D),
      logoAsset: 'asset/bank_icon/kbank.png',
    ),
    Bank(
      id: 'ktb',
      name: 'Krungthai Bank',
      nameTh: 'กรุงไทย',
      shortName: 'KTB',
      color: Color(0xFF00AEEF),
      logoAsset: 'asset/bank_icon/ktb.png',
    ),
    Bank(
      id: 'bbl',
      name: 'Bangkok Bank',
      nameTh: 'กรุงเทพ',
      shortName: 'BBL',
      color: Color(0xFF003082),
      logoAsset: 'asset/bank_icon/bbl.png',
    ),
    Bank(
      id: 'krungsri',
      name: 'Bank of Ayudhya',
      nameTh: 'กรุงศรี',
      shortName: 'Krungsri',
      color: Color(0xFF6B5B45),
      logoAsset: 'asset/bank_icon/krungsri.png',
    ),
    Bank(
      id: 'ttb',
      name: 'TMBThanachart Bank',
      nameTh: 'ทหารไทยธนชาต',
      shortName: 'TTB',
      color: Color(0xFF0078D7),
      logoAsset: 'asset/bank_icon/ttb.png',
    ),
    Bank(
      id: 'gsb',
      name: 'Government Savings Bank',
      nameTh: 'ออมสิน',
      shortName: 'GSB',
      color: Color.fromARGB(255, 202, 32, 125),
      logoAsset: 'asset/bank_icon/gsb.png',
    ),
    Bank(
      id: 'baac',
      name: 'Bank for Agriculture',
      nameTh: 'ธ.ก.ส.',
      shortName: 'BAAC',
      color: Color(0xFF2E7D32),
      logoAsset: 'asset/bank_icon/baac.png',
    ),
  ];
}
