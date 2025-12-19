package br.com.bjj.rest.pesquisa;

import br.com.bjj.services.pesquisa.PesquisarService;
import lombok.AllArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/pesquisa")
@AllArgsConstructor
public class PesquisarResource {

    private final PesquisarService pesquisarService;

    @GetMapping(path = "", produces = "application/json")
    public PesquisarService.Resultado pesquisar(@RequestParam("termo") String termo) {
        return pesquisarService.buscar(termo);
    }
}