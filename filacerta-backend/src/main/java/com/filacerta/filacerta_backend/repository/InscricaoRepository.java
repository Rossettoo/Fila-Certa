package com.filacerta.filacerta_backend.repository;

import com.filacerta.filacerta_backend.model.Inscricao;
import com.filacerta.filacerta_backend.model.StatusInscricao;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface InscricaoRepository extends JpaRepository<Inscricao, Long> {
    boolean existsByCriancaCpfAndStatus(String cpf, StatusInscricao status);

    Optional<Inscricao> findFirstByTurmaIdAndStatusOrderByPontuacaoDescDataCadastroAsc(Long turmaId, StatusInscricao status);

    List<Inscricao> findByTurmaIdAndStatusOrderByPontuacaoDescDataCadastroAsc(Long turmaId, StatusInscricao status);

    List<Inscricao> findByDataCadastroBetweenOrderByDataCadastroAsc(LocalDateTime inicio, LocalDateTime fim);

    @EntityGraph(attributePaths = "historico")
    @Query("select inscricao from Inscricao inscricao where inscricao.id = :id")
    Optional<Inscricao> findByIdWithHistorico(@Param("id") Long id);

    @EntityGraph(attributePaths = {"responsavel", "crianca", "turma", "criterios"})
    @Query("select inscricao from Inscricao inscricao where inscricao.id = :id")
    Optional<Inscricao> findByIdWithDetalhes(@Param("id") Long id);
}
