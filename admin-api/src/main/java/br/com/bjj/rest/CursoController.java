package br.com.bjj.rest;

import br.com.bjj.data.CursoDTO;
import br.com.bjj.mappers.CursoMapper;
import br.com.bjj.repositories.CursoRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/cursos")
@RequiredArgsConstructor
public class CursoController {

    private final CursoRepository cursoRepo;
    private final CursoMapper mapper;

    /** GET /cursos – lista tudo (com árvore completa) */
    @GetMapping
    public List<CursoDTO> listar() {
        return cursoRepo.findAll()
                .stream()
                .map(mapper::toDto)
                .toList();
    }

    /** PUT /cursos/{id} – cria ou atualiza curso (payload árvore) */
    @PutMapping("/{id}")
    public ResponseEntity<CursoDTO> salvar(@PathVariable String id,
                                           @RequestBody CursoDTO dto) {
        if (!id.equals(dto.id())) {
            return ResponseEntity.badRequest().build();
        }
        var salvo = mapper.upsert(dto);
        return ResponseEntity.ok(mapper.toDto(salvo));
    }
}