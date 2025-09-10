{{/*
    Expand the name of the chart.
*/}}
{{- define "next-app-serve.name" -}}
    {{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
    Create a default fully qualified app name.
    We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
    If release name contains chart name it will be used as a full name.
    https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#dns-label-names
*/}}
{{- define "next-app-serve.fullname" -}}
    {{- if .Values.fullnameOverride -}}
        {{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
    {{- else -}}
        {{- $name := default .Chart.Name .Values.nameOverride -}}
        {{- if contains $name .Release.Name -}}
            {{- .Release.Name | trunc 63 | trimSuffix "-" -}}
        {{- else -}}
            {{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
        {{- end -}}
    {{- end -}}
{{- end -}}

{{/*
    Create chart name and version as used by the chart label.
*/}}
{{- define "next-app-serve.chart" -}}
    {{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Return the proper image name with tag
*/}}
{{- define "next-app-serve.container_image" -}}
{{- $imageName := required ".Values.image.name" .Values.image.name -}}
{{- $imageTag := required ".Values.image.tag" .Values.image.tag -}}
{{- printf "%s:%s" $imageName $imageTag -}}
{{- end -}}

{{/*
Extract platform, repo, and image name from image repository and return as labels
Usage: {{ include "next-app-serve.ingress_project_labels" . }}
*/}}
{{- define "next-app-serve.ingress_project_labels" -}}
{{- $image := .Values.image.name | default "" -}}
{{- $parts := splitList "/" $image -}}

{{- $registry := (index $parts 0 | default "") -}}
{{- $org := "" -}}
{{- if ge (len $parts) 2 }}
  {{- $org = index $parts 1 -}}
{{- end }}

{{- $imageNameParts := list -}}
{{- range $i, $val := $parts }}
  {{- if ge (int $i) 2 }}
    {{- $imageNameParts = append $imageNameParts $val }}
  {{- end }}
{{- end }}

{{- $imageName := join "/" $imageNameParts -}}

{{- $tagRaw := .Values.image.tag -}}
{{- $tagRawList := splitList "" $tagRaw -}}
{{- $tagRawLength := len $tagRawList -}}

{{- $tagTruncated := "" -}}
{{- if lt $tagRawLength 63 -}}
  {{- $tagTruncated = $tagRaw -}}
{{- else -}}
  {{- $tagRawStart := sub $tagRawLength 63 -}}
  {{- $tagRawLast63Chars := slice $tagRawList $tagRawStart $tagRawLength -}}
  {{- $tagTruncated = join "" $tagRawLast63Chars -}}
{{- end -}}

next-app-serve/docker-registry: {{ $registry | quote }}
next-app-serve/docker-org: {{ $org | quote }}
next-app-serve/docker-name: {{ $imageName | quote }}
next-app-serve/docker-truncated-tag: {{ $tagTruncated | quote }}
{{- end }}

{{/*
Generate image metadata
*/}}
{{- define "next-app-serve.imageConfig" -}}
{{- $default := deepCopy .Default -}}
{{- $override := deepCopy (default dict .Override) -}}
{{- $merged := (
    merge
        (dict)
        $override
        $default
    )
-}}
image: "{{ printf "%s:%s" $merged.name $merged.tag }}"
imagePullPolicy: {{ default "IfNotPresent" $merged.imagePullPolicy }}
{{- end }}
