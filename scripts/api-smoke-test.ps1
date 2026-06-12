$ErrorActionPreference = 'Stop'

$base = 'http://localhost:8080/api'
$suffix = Get-Date -Format 'yyyyMMddHHmmss'

function Post-Json($url, $body) {
    Invoke-RestMethod -Uri $url -Method Post -Body ($body | ConvertTo-Json -Depth 8) -ContentType 'application/json'
}

function Get-ErrorBody($errorRecord) {
    if ($errorRecord.ErrorDetails.Message) {
        return $errorRecord.ErrorDetails.Message
    }

    $response = $errorRecord.Exception.Response
    if ($null -eq $response) {
        return $errorRecord.Exception.Message
    }

    $reader = [System.IO.StreamReader]::new($response.GetResponseStream())
    return $reader.ReadToEnd()
}

$criteriosAlta = @(
    @{ tipo = 'BOLSA_FAMILIA'; comprovado = $true; docUrl = '' },
    @{ tipo = 'FAMILIA_MONOPARENTAL'; comprovado = $true; docUrl = '' },
    @{ tipo = 'CRIANCA_COM_DEFICIENCIA'; comprovado = $false; docUrl = '' },
    @{ tipo = 'MAE_MEDIDA_PROTETIVA'; comprovado = $false; docUrl = '' },
    @{ tipo = 'CRIANCA_MEDIDA_PROTECAO'; comprovado = $false; docUrl = '' },
    @{ tipo = 'FILHO_ADOLESCENTE_MSE'; comprovado = $false; docUrl = '' },
    @{ tipo = 'FILHO_MAE_SOB_CUSTODIA'; comprovado = $false; docUrl = '' }
)

$criteriosBaixa = @(
    @{ tipo = 'BOLSA_FAMILIA'; comprovado = $true; docUrl = '' },
    @{ tipo = 'FAMILIA_MONOPARENTAL'; comprovado = $false; docUrl = '' },
    @{ tipo = 'CRIANCA_COM_DEFICIENCIA'; comprovado = $false; docUrl = '' },
    @{ tipo = 'MAE_MEDIDA_PROTETIVA'; comprovado = $false; docUrl = '' },
    @{ tipo = 'CRIANCA_MEDIDA_PROTECAO'; comprovado = $false; docUrl = '' },
    @{ tipo = 'FILHO_ADOLESCENTE_MSE'; comprovado = $false; docUrl = '' },
    @{ tipo = 'FILHO_MAE_SOB_CUSTODIA'; comprovado = $false; docUrl = '' }
)

$creche = Post-Json "$base/creches" @{
    nome = "Creche API Smoke $suffix"
    endereco = "Rua Smoke $suffix, 200"
}

$turma = Post-Json "$base/creches/$($creche.id)/turmas" @{
    faixaEtaria = "Turma Smoke $suffix"
    capacidade = 12
    vagasDisponiveis = 1
}

$cpfAlta = "8$($suffix.Substring(2, 10))"
$cpfBaixa = "6$($suffix.Substring(2, 10))"

$inscricaoAlta = Post-Json "$base/inscricoes/simples" @{
    turmaId = $turma.id
    crianca = @{
        nome = "Crianca Smoke Alta $suffix"
        cpf = $cpfAlta
        dataNascimento = '2021-01-10'
    }
    responsavel = @{
        nome = "Responsavel Smoke Alta $suffix"
        cpf = "7$($suffix.Substring(2, 10))"
        telefone = '11999990001'
        email = "alta$suffix@example.com"
    }
    criterios = $criteriosAlta
}

$inscricaoBaixa = Post-Json "$base/inscricoes/simples" @{
    turmaId = $turma.id
    crianca = @{
        nome = "Crianca Smoke Baixa $suffix"
        cpf = $cpfBaixa
        dataNascimento = '2021-02-10'
    }
    responsavel = @{
        nome = "Responsavel Smoke Baixa $suffix"
        cpf = "5$($suffix.Substring(2, 10))"
        telefone = '11999990002'
        email = "baixa$suffix@example.com"
    }
    criterios = $criteriosBaixa
}

try {
    Post-Json "$base/inscricoes/simples" @{
        turmaId = $turma.id
        crianca = @{
            nome = "Crianca Smoke Duplicada $suffix"
            cpf = $cpfBaixa
            dataNascimento = '2021-02-10'
        }
        responsavel = @{
            nome = "Responsavel Smoke Duplicidade $suffix"
            cpf = "4$($suffix.Substring(2, 10))"
            telefone = '11999990003'
            email = "duplicada$suffix@example.com"
        }
        criterios = $criteriosBaixa
    } | Out-Null
    throw 'Duplicidade de crianca ativa passou indevidamente.'
} catch {
    $erroDuplicada = Get-ErrorBody $_
}

$filaAntes = Invoke-RestMethod -Uri "$base/turmas/$($turma.id)/fila" -Method Get
$vagaAberta = Post-Json "$base/turmas/$($turma.id)/abrir-vaga" @{}
$alocacao = Post-Json "$base/turmas/$($turma.id)/alocar/$($inscricaoAlta.id)" @{}
$filaDepois = Invoke-RestMethod -Uri "$base/turmas/$($turma.id)/fila" -Method Get
$historico = Invoke-RestMethod -Uri "$base/inscricoes/$($inscricaoAlta.id)/historico" -Method Get
$documentos = Invoke-RestMethod -Uri "$base/documentos/pendentes" -Method Get

[pscustomobject]@{
    crecheCriada = $creche.id
    turmaCriada = $turma.id
    inscricaoAlta = $inscricaoAlta.id
    inscricaoBaixa = $inscricaoBaixa.id
    primeiraFilaAntes = $filaAntes[0].nomeCrianca
    cpfPrimeiraFila = $filaAntes[0].cpfCrianca
    pontuacaoPrimeira = $filaAntes[0].pontuacao
    erroDuplicada = $erroDuplicada
    vagaAbertaMensagem = $vagaAberta.mensagem
    vagasDepoisAbrir = $vagaAberta.vagasDisponiveis
    alocado = $alocacao.convocado.nomeCrianca
    vagasDepoisAlocar = $alocacao.vagasDisponiveis
    filaDepoisQuantidade = $filaDepois.Count
    historicoAlta = ($historico.descricao -join ' | ')
    documentosPendentes = $documentos.Count
} | Format-List
