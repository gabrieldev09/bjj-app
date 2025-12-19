package br.com.bjj.rest;

import br.com.bjj.dtos.CategoriaDTO;
import br.com.bjj.models.Categoria;
import br.com.bjj.repositories.CategoriaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/categorias")
@RequiredArgsConstructor
public class CategoriaController {

    private final CategoriaRepository repo;

    /** GET /categorias – lista ordenada */
    @GetMapping
    public List<CategoriaDTO> listar() {
        return repo.buscarTodasOrdenadasPorNome()
                .stream()
                .map(CategoriaDTO::of)
                .toList();
    }

    /** POST /categorias – cria nova */
    @PostMapping
    public ResponseEntity<CategoriaDTO> criar(@RequestBody CategoriaDTO dto) {
        var entidade = new Categoria();
        entidade.setId(dto.id() == null || dto.id().isBlank()
                ? UUID.randomUUID().toString()
                : dto.id());
        entidade.setNome(dto.nome());
        entidade.setHabilitado(dto.habilitado());
        repo.save(entidade);

        return ResponseEntity
                .created(URI.create("/categorias/" + entidade.getId()))
                .body(CategoriaDTO.of(entidade));
    }

    /** PUT /categorias/{id} – atualiza existente */
    @PutMapping("/{id}")
    public ResponseEntity<CategoriaDTO> atualizar(@PathVariable String id,
                                                  @RequestBody CategoriaDTO dto) {
        var entidade = repo.findById(id)
                .orElseGet(Categoria::new);
        entidade.setId(id);
        entidade.setNome(dto.nome());
        entidade.setHabilitado(dto.habilitado());
        repo.save(entidade);

        return ResponseEntity.ok(CategoriaDTO.of(entidade));
    }
}