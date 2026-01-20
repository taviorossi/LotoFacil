import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// Serviço para compressão e descompressão de dados usando GZip
class CompressionService {
  /// Comprime uma string usando GZip e retorna base64
  String compressString(String data) {
    try {
      final bytes = utf8.encode(data);
      final compressed = gzip.encode(bytes);
      return base64Encode(compressed);
    } catch (e) {
      debugPrint('Erro ao comprimir dados: $e');
      // Retorna dados não comprimidos em caso de erro
      return base64Encode(utf8.encode(data));
    }
  }
  
  /// Descomprime uma string base64 comprimida com GZip
  String decompressString(String compressedData) {
    try {
      final compressedBytes = base64Decode(compressedData);
      final decompressed = gzip.decode(compressedBytes);
      return utf8.decode(decompressed);
    } catch (e) {
      debugPrint('Erro ao descomprimir dados: $e');
      // Tenta decodificar como base64 simples (dados antigos não comprimidos)
      try {
        return utf8.decode(base64Decode(compressedData));
      } catch (e2) {
        debugPrint('Erro ao decodificar dados não comprimidos: $e2');
        rethrow;
      }
    }
  }
  
  /// Comprime uma lista de strings
  String compressStringList(List<String> dataList) {
    try {
      final jsonData = json.encode(dataList);
      return compressString(jsonData);
    } catch (e) {
      debugPrint('Erro ao comprimir lista de strings: $e');
      rethrow;
    }
  }
  
  /// Descomprime uma lista de strings
  List<String> decompressStringList(String compressedData) {
    try {
      final jsonData = decompressString(compressedData);
      final decoded = json.decode(jsonData) as List;
      return decoded.cast<String>();
    } catch (e) {
      debugPrint('Erro ao descomprimir lista de strings: $e');
      rethrow;
    }
  }
  
  /// Comprime dados JSON
  String compressJson(Map<String, dynamic> jsonData) {
    try {
      final jsonString = json.encode(jsonData);
      return compressString(jsonString);
    } catch (e) {
      debugPrint('Erro ao comprimir JSON: $e');
      rethrow;
    }
  }
  
  /// Descomprime dados JSON
  Map<String, dynamic> decompressJson(String compressedData) {
    try {
      final jsonString = decompressString(compressedData);
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Erro ao descomprimir JSON: $e');
      rethrow;
    }
  }
}
