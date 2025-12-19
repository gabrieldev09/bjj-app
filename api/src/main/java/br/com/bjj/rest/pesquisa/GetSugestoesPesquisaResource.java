package br.com.bjj.rest.pesquisa;

import br.com.bjj.services.pesquisa.BuscarSugestoesPesquisaService;
import lombok.AllArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/pesquisa")
@AllArgsConstructor
public class GetSugestoesPesquisaResource {

    private final BuscarSugestoesPesquisaService buscarSugestoesPesquisaService;

    @GetMapping(path = "/sugestoes", produces = MediaType.APPLICATION_JSON_VALUE)
    public BuscarSugestoesPesquisaService.Resultado buscar() {
        return buscarSugestoesPesquisaService.buscar();
    }
}