package br.com.bjj.services;

import br.com.bjj.config.ImagensProperties;
import br.com.bjj.dtos.ImagemDto;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.*;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
@RequiredArgsConstructor
public class ImagemService {

    private final ImagensProperties props;

    public List<ImagemDto> listar() {
        Path root = Paths.get(props.basePath());

        try (Stream<Path> stream = Files.walk(root, 1)) {   // profundidade 1 = não desce recursivamente
            return stream
                    .filter(Files::isRegularFile)
                    .map(root::relativize)                 // caminho relativo a /opt/imagens
                    .map(Path::toString)
                    .map(rel -> new ImagemDto(props.urlPrefix() + rel))
                    .collect(Collectors.toList());
        } catch (IOException e) {
            throw new RuntimeException("Falha ao listar imagens", e);
        }
    }

    /* ---------- UPLOAD ---------- */
    public ImagemDto salvar(MultipartFile arquivo) {

        // 1) Verifica extensão permitida
        String nomeOriginal = arquivo.getOriginalFilename();
        if (nomeOriginal == null || !nomeOriginal.matches("(?i).+\\.(jpg|jpeg|webp|png)$")) {
            throw new IllegalArgumentException("Apenas .jpg, .png ou .webp são aceitos.");
        }

        String extensao = nomeOriginal.substring(nomeOriginal.lastIndexOf('.')).toLowerCase(); // .jpg / .webp
        String nomeGerado = UUID.randomUUID() + extensao;

        Path destino = Paths.get(props.basePath()).resolve(nomeGerado);

        try {
            // Garante que o diretório exista
            Files.createDirectories(destino.getParent());

            // Salva o arquivo
            arquivo.transferTo(destino);

            // Constrói URL pública
            return new ImagemDto(props.urlPrefix() + nomeGerado);

        } catch (IOException e) {
            throw new RuntimeException("Falha ao salvar imagem", e);
        }
    }
}