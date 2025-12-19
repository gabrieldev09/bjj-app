package br.com.bjj.rest;


import br.com.bjj.dtos.ImagemDto;
import br.com.bjj.services.ImagemService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequiredArgsConstructor
public class ImagemController {

    private final ImagemService imagemService;

    @GetMapping("/imagens")
    public List<ImagemDto> listarImagens() {
        return imagemService.listar();
    }

    /** POST /imagens - upload */
    @PostMapping(value = "/imagens",
            consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ImagemDto enviarImagem(@RequestPart("arquivo") MultipartFile arquivo) {
        return imagemService.salvar(arquivo);
    }
}