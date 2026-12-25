{% macro frequency(column) -%}
case {{ column }} when 'A' then 'annual' when 'Q' then 'quarterly' when 'M' then 'monthly' end
{%- endmacro %}
