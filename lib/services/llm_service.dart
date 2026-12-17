import 'dart:io';
import 'package:llama_cpp_dart/llama_cpp_dart.dart';

class LlmService {
  LlamaParent? _llamaParent;
  bool isLoaded = false;

  // आपके फोन का वही फोल्डर जहाँ आपने फाइल रखी है
  final String modelPath =
      '/storage/emulated/0/Xahi/assets/models/Qwen2.5-1.5B-Instruct-Q4_K_M.gguf';

  Future<String> initModel() async {
    final file = File(modelPath);
    if (!await file.exists()) {
      return "Error: मॉडल फाइल नहीं मिली! कृपया चेक करें: $modelPath";
    }

    try {
      final loadCommand = LlamaLoad(
        path: modelPath,
        modelParams: ModelParams(),
        contextParams: ContextParams()..nCtx = 2048,
        samplingParams: SamplerParams()..temp = 0.7,
      );

      _llamaParent = LlamaParent(loadCommand);
      await _llamaParent!.init();
      isLoaded = true;
      return "Xahi का दिमाग (Qwen 2.5) तैयार है!";
    } catch (e) {
      return "मॉडल लोड करने में समस्या: $e";
    }
  }

  Stream<String> askXahi(String userPrompt) {
    if (!isLoaded || _llamaParent == null) {
      return Stream.value("पहले मॉडल को लोड करें।");
    }

    // Qwen 2.5 Instruct का आधिकारिक Chat Format
    final formattedPrompt =
        "<|im_start|>system\nतुम Xahi हो, जाहिद (Zahid) के निजी और मददगार AI एजेंट। हमेशा हिंदी या हिंग्लिश में छोटा और सटीक जवाब दो।<|im_end|>\n"
        "<|im_start|>user\n$userPrompt<|im_end|>\n"
        "<|im_start|>assistant\n";

    _llamaParent!.sendPrompt(formattedPrompt);
    return _llamaParent!.stream;
  }

  void dispose() {
    _llamaParent?.dispose();
  }
}
