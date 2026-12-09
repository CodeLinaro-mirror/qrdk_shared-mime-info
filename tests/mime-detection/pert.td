<?xml version="1.0" encoding="iso-8859-1"?>
<database xmlns:ToutDoux="toutdoux/1.0.5" name="" comment="">
  <tables>
    <table name="item" comment="">
      <fields>
        <field name="name" comment="">
          <properties>
            <property name="type" value="varchar(200)"/>
          </properties>
        </field>
        <field name="td_id" comment="">
          <properties>
            <property name="type" value="serial"/>
            <property name="constraint" value="primary key"/>
          </properties>
        </field>
        <field name="td_obso" comment="">
          <properties>
            <property name="type" value="bool"/>
            <property name="default" value="f"/>
          </properties>
        </field>
        <field name="td_x" comment="">
          <properties>
            <property name="type" value="int4"/>
          </properties>
        </field>
        <field name="td_y" comment="">
          <properties>
            <property name="type" value="int4"/>
          </properties>
        </field>
      </fields>
      <rules/>
      <functions/>
    </table>
    <table name="item_net" comment="">
      <fields>
        <field name="td_id" comment="">
          <properties>
            <property name="type" value="int4"/>
          </properties>
        </field>
        <field name="td_id_parent" comment="">
          <properties>
            <property name="type" value="int4"/>
          </properties>
        </field>
      </fields>
      <rules/>
      <functions/>
    </table>
  </tables>
  <mods>
    <mod name="network" name_param="Pert" group="" comment="" icon="icon_notes.xpm">
      <tables>
        <table name="item" table="item">
          <fields>
            <field name="name" table_field="name"/>
            <field name="td_id" table_field="td_id"/>
            <field name="td_obso" table_field="td_obso"/>
          </fields>
        </table>
        <table name="item_net" table="item_net">
          <fields>
            <field name="td_id" table_field="td_id"/>
            <field name="td_id_parent" table_field="td_id_parent"/>
          </fields>
        </table>
      </tables>
      <interface/>
      <bench>
        <field _name="Name" table_field="name">
          <properties>
            <property name="bench refresh query" value="TD_CURRENT name;"/>
            <property name="bench visible query" value="TD_CURRENT td_id;"/>
          </properties>
        </field>
      </bench>
      <etabliste/>
      <menu/>
    </mod>
  </mods>
  <datatables>
    <datatable table="item">
      <items/>
    </datatable>
    <datatable table="item_net">
      <items/>
    </datatable>
  </datatables>
</database>
