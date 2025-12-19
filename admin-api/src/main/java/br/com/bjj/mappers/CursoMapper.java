package br.com.bjj.mappers;

import br.com.bjj.data.AulaDTO;
import br.com.bjj.data.CursoDTO;
import br.com.bjj.data.ModuloDTO;
import br.com.bjj.models.Aula;
import br.com.bjj.models.CategoriaAula;
import br.com.bjj.models.Curso;
import br.com.bjj.models.Modulo;
import br.com.bjj.repositories.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.comparator.Comparators;

import java.util.Comparator;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CursoMapper {

    private final ModuloRepository moduloRepo;
    private final AulaRepository aulaRepo;
    private final CategoriaRepository categoriaRepo;
    private final CategoriaAulaRepository catAulaRepo;

    /* -------- ENTIDADE → DTO -------- */

    public CursoDTO toDto(Curso c) {
        List<ModuloDTO> modDtos = moduloRepo.buscarPorIdCurso(c.getId())
                .stream()
                .map(this::toDto)
                .sorted(Comparator.comparingInt(ModuloDTO::ordem))
                .toList();

        return new CursoDTO(
                c.getId(), c.getNome(), c.getDescricao(),
                c.getUrlImagemCapa(), c.isHabilitado(), modDtos
        );
    }

    private ModuloDTO toDto(Modulo m) {
        List<AulaDTO> aulas = aulaRepo.findAll()          // ou query específica
                .stream()
                .filter(a -> a.getModulo().equals(m))
                .map(this::toDto)
                .sorted(Comparator.comparingInt(AulaDTO::ordem))
                .toList();

        return new ModuloDTO(
                m.getId(), m.getNome(), m.getDescricao(),
                m.getUrlImagemCapa(), m.getOrdem(), m.isHabilitado(), aulas
        );
    }

    private AulaDTO toDto(Aula a) {
        List<String> cats = catAulaRepo.findAll()          // poderia otimizar
                .stream()
                .filter(ca -> ca.getId().getIdAula().equals(a.getId()))
                .map(ca -> ca.getId().getIdCategoria())
                .toList();

        return new AulaDTO(
                a.getId(), a.getNome(), a.getDescricao(),
                a.getUrlImagemCapa(), a.getUrlVideo(),
                a.getOrdem(), a.getDuracaoEmSegundos(),
                a.isHabilitado(), cats
        );
    }

    /* -------- DTO → ENTIDADES -------- */

    @Transactional
    public Curso upsert(CursoDTO dto) {

        // 1) Curso
        var curso = new Curso();
        curso.setId(dto.id());
        curso.setNome(dto.nome());
        curso.setDescricao(dto.descricao());
        curso.setUrlImagemCapa(dto.urlImagemCapa());
        curso.setHabilitado(dto.habilitado());

        curso = cursoRepo.save(curso);

        // 2) Módulos
        for (ModuloDTO mDto : dto.modulos()) {
            var modulo = new Modulo();
            modulo.setId(mDto.id());
            modulo.setNome(mDto.nome());
            modulo.setDescricao(mDto.descricao());
            modulo.setUrlImagemCapa(mDto.urlImagemCapa());
            modulo.setOrdem(mDto.ordem());
            modulo.setHabilitado(mDto.habilitado());
            modulo.setCurso(curso);
            moduloRepo.save(modulo);

            // 3) Aulas
            for (AulaDTO aDto : mDto.aulas()) {
                var aula = new Aula();
                aula.setId(aDto.id());
                aula.setNome(aDto.nome());
                aula.setDescricao(aDto.descricao());
                aula.setUrlImagemCapa(aDto.urlImagemCapa());
                aula.setUrlVideo(aDto.urlVideo());
                aula.setDuracaoEmSegundos(aDto.duracaoEmSegundos());
                aula.setOrdem(aDto.ordem());
                aula.setHabilitado(aDto.habilitado());
                aula.setModulo(modulo);
                aulaRepo.save(aula);

                // 4) Categorias
                catAulaRepo.deleteAll(
                        catAulaRepo.findAll()
                                .stream()
                                .filter(ca -> ca.getId().getIdAula().equals(aula.getId()))
                                .toList()
                );
                for (String idCat : aDto.categorias()) {
                    CategoriaAula ca = new CategoriaAula();
                    ca.setId(new CategoriaAula.Id(idCat, aula.getId()));
                    catAulaRepo.save(ca);
                }
            }
        }
        return curso;
    }

    /* repos injetados */
    private final CursoRepository cursoRepo;
}