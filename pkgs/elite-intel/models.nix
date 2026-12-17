# The speech, voice and embedding models EliteIntel loads from beside its jar.
#
# Upstream keeps them in Git LFS, so the source tarball only carries pointer
# files for them. Each pointer is replaced by the same file fetched from where
# it is published, pinned by the pointer's oid (the sha256 of the content).
# The package checks every pointer against its pin, so a release that changes
# a model fails to build until its pin here is updated.
{
  fetchurl,
  src,
}:

let
  huggingFace = repo: rev: file: oid: {
    inherit oid;
    file = fetchurl {
      url = "https://huggingface.co/${repo}/resolve/${rev}/${file}";
      hash = "sha256:${oid}";
    };
  };

  parakeet = huggingFace "csukuangfj/sherpa-onnx-nemo-parakeet-tdt-0.6b-v3-int8" "2bda32ec70b097a55adaa07d9a7173915b43cc78";
  supertonic = huggingFace "csukuangfj2/sherpa-onnx-supertonic-3-tts-int8-2026-05-11" "cca5a0e6c96e1d2c720986bf7e75fcc81dee3ae4";
  ruaccent = huggingFace "ruaccent/accentuator" "b78ae5ea1e62beaf138bed1865cd8c3b0b5ca855";
  e5 = huggingFace "Xenova/multilingual-e5-small" "761b726dd34fb83930e26aab4e9ac3899aa1fa78";

  # Files only published in upstream's own LFS storage.
  eliteIntel = path: oid: {
    inherit oid;
    file = fetchurl {
      url = "https://github.com/SudoKrondor/EliteIntel/raw/${src.rev}/distribution/${path}";
      hash = "sha256:${oid}";
    };
  };
in
{
  # Path under distribution/ -> the pinned file replacing its LFS pointer.
  files = {
    "parakeet/encoder.int8.onnx" =
      parakeet "encoder.int8.onnx" "acfc2b4456377e15d04f0243af540b7fe7c992f8d898d751cf134c3a55fd2247";
    "parakeet/decoder.int8.onnx" =
      parakeet "decoder.int8.onnx" "179e50c43d1a9de79c8a24149a2f9bac6eb5981823f2a2ed88d655b24248db4e";
    "parakeet/joiner.int8.onnx" =
      parakeet "joiner.int8.onnx" "3164c13fc2821009440d20fcb5fdc78bff28b4db2f8d0f0b329101719c0948b3";

    "tts/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/duration_predictor.int8.onnx" =
      supertonic "duration_predictor.int8.onnx" "c3eb91414d5ff8a7a239b7fe9e34e7e2bf8a8140d8375ffb14718b1c639325db";
    "tts/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/text_encoder.int8.onnx" =
      supertonic "text_encoder.int8.onnx" "c7befd5ea8c3119769e8a6c1486c4edc6a3bc8365c67621c881bbb774b9902ff";
    "tts/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/unicode_indexer.bin" =
      supertonic "unicode_indexer.bin" "8402ca48e5189a8950138580b0fff64db6f072f24ac07cd54ba8b2fbb9883b30";
    "tts/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/vector_estimator.int8.onnx" =
      supertonic "vector_estimator.int8.onnx" "20cd86fa5c6effedfda0e7cffe5b0569ca401c440a0c3a1d72bf39286c0db3fd";
    "tts/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/vocoder.int8.onnx" =
      supertonic "vocoder.int8.onnx" "e923d60f53f95eb1ce235f1dc33ec56d9c057823c96fa6f8acf98f32b0da6152";
    # Upstream's own repack with its speaker cast; the app hardcodes speaker ids.
    "tts/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/voice.bin" =
      eliteIntel "tts/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/voice.bin" "72dddbd36c8eb078a3b3578c4832ace66f702bda3daa38e045c60f7cdef298e2";

    "tts/ruaccent-tiny2.1/nn/nn_accent/model.onnx" =
      ruaccent "nn/nn_accent/model.onnx" "4e393144e45626f6f1062a0784ef06f921b97321a8e7b87ac2a09a892286500a";
    "tts/ruaccent-tiny2.1/nn/nn_omograph/tiny2.1/model.onnx" =
      ruaccent "nn/nn_omograph/tiny2.1/model.onnx" "2f60ac3391b6ac2500792dc9125414c95767b6b3c49adb8472b7ab6574fe84e8";
    "tts/ruaccent-tiny2.1/nn/nn_yo_homograph_resolver/model.onnx" =
      ruaccent "nn/nn_yo_homograph_resolver/model.onnx" "42cc85bf0c4b319dfe3d89fa17b162a92fd5e1c651a657cb3d5f44978d4e70ac";

    "embed/multilingual-e5-small/model_quantized.onnx" =
      e5 "onnx/model_quantized.onnx" "f80102d3f2a1229f387d3c81909990d8945513e347b0eab049f7de3c6f98c193";
    "embed/multilingual-e5-small/tokenizer.json" =
      e5 "tokenizer.json" "0b44a9d7b51c3c62626640cda0e2c2f70fdacdc25bbbd68038369d14ebdf4c39";
  };
}
