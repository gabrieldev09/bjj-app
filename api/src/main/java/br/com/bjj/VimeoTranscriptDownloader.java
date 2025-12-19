package br.com.bjj;

import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.google.gson.GsonBuilder;
import org.json.JSONArray;
import org.json.JSONObject;

public class VimeoTranscriptDownloader {


    public static String downloadTranscript(String videoUrl, String accessToken) throws IOException {
        String videoId = extractVideoId(videoUrl);
        if (videoId == null) {
            throw new IllegalArgumentException("URL inválida do Vimeo.");
        }

        // Passo 1: Buscar lista de transcrições
        String apiUrl = "https://api.vimeo.com/videos/" + videoId + "/texttracks";
        HttpURLConnection conn = (HttpURLConnection) new URL(apiUrl).openConnection();
        conn.setRequestProperty("Authorization", "bearer " + accessToken);
        conn.setRequestProperty("Accept", "application/json");

        if (conn.getResponseCode() != 200) {
            throw new IOException("Erro ao acessar API do Vimeo: " + conn.getResponseCode());
        }

        String json = readStream(conn.getInputStream());
        JSONObject jsonObj = new JSONObject(json);
        JSONArray data = jsonObj.getJSONArray("data");

        if (data.isEmpty()) {
            throw new IOException("Nenhuma transcrição encontrada para o vídeo.");
        }

        // Usar a primeira transcrição disponível
        String captionUrl = data.getJSONObject(0).getString("link");

        // Passo 2: Baixar a transcrição .vtt
        HttpURLConnection vttConn = (HttpURLConnection) new URL(captionUrl).openConnection();
        vttConn.setRequestProperty("Authorization", "bearer " + accessToken);

        if (vttConn.getResponseCode() != 200) {
            throw new IOException("Erro ao baixar transcrição: " + vttConn.getResponseCode());
        }

        return readStream(vttConn.getInputStream());
    }

    private static String extractVideoId(String url) {
        // Extrai ID do vídeo do tipo: https://vimeo.com/123456789
        String[] parts = url.split("/");
        for (int i = parts.length - 1; i >= 0; i--) {
            if (parts[i].matches("\\d+")) {
                return parts[i];
            }
        }
        return null;
    }

    private static String readStream(InputStream input) throws IOException {
        BufferedReader reader = new BufferedReader(new InputStreamReader(input));
        StringBuilder sb = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) {
            sb.append(line).append("\n");
        }
        return sb.toString();
    }

    // Exemplo de uso
    public static void main(String[] args) {

        List<String> urlsVideos = Arrays.asList(
                "https://vimeo.com/1089883590",
                "https://vimeo.com/1089882348",
                "https://vimeo.com/1089883752",
                "https://vimeo.com/1089884070",
                "https://vimeo.com/1089883468",

                "https://vimeo.com/1089883973",
                "https://vimeo.com/1089883080",
                "https://vimeo.com/1089883232",
                "https://vimeo.com/1089883362",
                "https://vimeo.com/1089869683",

                "https://vimeo.com/1089868982",
                "https://vimeo.com/1089869214",
                "https://vimeo.com/1089870018",
                "https://vimeo.com/1089869909",
                "https://vimeo.com/1089867860",

                "https://vimeo.com/1089868662",
                "https://vimeo.com/1089869609"

                );

        String token = "04d30ad8b8e9917bafccc505001a7ff8"; // substitua pelo seu token

        Map<String, String> mapaTranscricoes = new HashMap<>();

        for (var url : urlsVideos) {
            System.out.println("Baixando transcrição para: " + url);
            try {
                String transcricao = downloadTranscript(url, token);
                mapaTranscricoes.put(url, transcricao);
            } catch (Exception e) {
                System.err.println("Erro: " + e.getMessage());
            }
        }

        var gson = new GsonBuilder().setPrettyPrinting().create();
        try (PrintWriter out = new PrintWriter(new FileOutputStream("/Users/kelvio/Downloads/trancricoes_fundamentos.json"))) {
            out.println(gson.toJson(mapaTranscricoes));
            System.out.println("Transcrições salvas em /Users/kelvio/Downloads/trancricoes_fundamentos.json");
        } catch (
                FileNotFoundException e) {
            throw new RuntimeException(e);
        }
    }
}