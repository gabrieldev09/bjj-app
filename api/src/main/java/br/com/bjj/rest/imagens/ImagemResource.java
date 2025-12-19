package br.com.bjj.rest.imagens;

import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.concurrent.TimeUnit;

@RestController
public class ImagemResource {

    private static final Path BASE_DIR =
            Paths.get("/opt/imagens").toAbsolutePath().normalize();

    /**
     * Ex.: GET /imagens/banner-home.png
     */
    @GetMapping("/imagens/**")
    public ResponseEntity<Resource> servirImagem(HttpServletRequest request) throws IOException {

        String requestPath = request.getRequestURI().replaceFirst("/imagens/", "");
        Path imagemPath = BASE_DIR.resolve(requestPath).normalize();

        if (!imagemPath.startsWith(BASE_DIR)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        }

        if (!Files.exists(imagemPath) || Files.isDirectory(imagemPath)) {
            return ResponseEntity.notFound().build();
        }

        Resource recurso = new UrlResource(imagemPath.toUri());
        String contentType = Files.probeContentType(imagemPath);
        if (contentType == null) {
            contentType = MediaType.APPLICATION_OCTET_STREAM_VALUE;
        }

        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(contentType))
                .cacheControl(CacheControl.maxAge(30, TimeUnit.DAYS))
                .body(recurso);
    }
}