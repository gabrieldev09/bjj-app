package br.com.bjj.data;

import java.util.List;

public record CursoDTO(
        String id,
        String nome,
        String descricao,
        String urlImagemCapa,
        boolean habilitado,
        List<ModuloDTO> modulos
) {}