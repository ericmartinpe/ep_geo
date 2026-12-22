# OpenStudio
# Copyright (c) 2008-2015, Alliance for Sustainable Energy.  All rights reserved.
# See the file "License.txt" for additional terms and conditions.


module LegacyOpenStudio

  # Abstract supercalls for all dialog interfaces
  # Everything in an interface is supposed to be independent of the GUI implementation.
  # The only link to the GUI is the call to the 'new' method of the GUI Dialog class.
  class DialogInterface

    attr_accessor :dialog, :hash


    def initialize(container = nil)
      @hash = Hash.new
      populate_hash

      # This is where subclasses will create the Dialog object.
      # @dialog = Dialog.new(self, @hash)
    end


    def populate_hash
      # Update hash values with data from the EnergyPlus object.
      # This method can be called externally when the EnergyPlus object changes.
      # Note:  Hash keys, e.g., 'name', are case sensitive!
      # @hash['key1'] = value1
      # @hash['key2'] = value2
    end


    def update
      populate_hash
      #show
      @dialog.update
    end


    def update_units
      @dialog.update_units
    end


    def show
      @dialog.show
      #update  # don't need this...causes double updates which is slow
    end


    def report
      # Report data from hash values back to the EnergyPlus object.
      # This method is called by the dialog when changes are finalized (usually on 'OK' or 'Apply')
      # Note:  Hash keys, e.g., 'name', are case sensitive!
      # value1 = @hash['key1']
      # value2 = @hash['key2']

      # Return value validates the user input and allows the dialog to close.
      # A false value can force the user to fix their input before closing is allowed.
      return(true)
    end


    def format_object_text(input_object)
      text = "#{input_object.class_name},\n"
      text += "  #{input_object.name};\n\n"
      
      # Add basic properties
      text += "Surface Type: #{input_object.get_property('surface_type', '')}\n"
      text += "Construction: #{input_object.get_property('construction_name', '')}\n"
      if input_object.is_class_name?("FenestrationSurface:Detailed")
        text += "Base Surface: #{input_object.get_property('building_surface_name', '')}\n"
        text += "Outside Boundary Object: #{input_object.get_property('outside_boundary_condition_object', '')}\n"
        text += "View Factor To Ground: #{input_object.get_property('view_factor_to_ground', '')}\n"
        text += "Frame And Divider: #{input_object.get_property('frame_and_divider_name', '')}\n"
        text += "Multiplier: #{input_object.get_property('multiplier', '')}\n"
      else
        text += "Zone: #{input_object.get_property('zone_name', '')}\n"
        text += "Outside Boundary: #{input_object.get_property('outside_boundary_condition', '')}\n"
      end

      # Add vertices: array format (BuildingSurface:Detailed etc.) or
      # flat vertex_N_x_coordinate fields (FenestrationSurface:Detailed)
      points = []
      vertices = input_object.get_property('vertices', [])
      if vertices && vertices.is_a?(Array) && !vertices.empty?
        vertices.each do |vertex|
          points << [vertex['vertex_x_coordinate'] || 0, vertex['vertex_y_coordinate'] || 0, vertex['vertex_z_coordinate'] || 0]
        end
      else
        num_vertices = input_object.get_property('number_of_vertices', 0).to_i
        (1..num_vertices).each do |i|
          points << [input_object.get_property("vertex_#{i}_x_coordinate", 0),
                     input_object.get_property("vertex_#{i}_y_coordinate", 0),
                     input_object.get_property("vertex_#{i}_z_coordinate", 0)]
        end
      end

      if !points.empty?
        text += "\nVertices (#{points.length}):\n"
        points.each_with_index do |(x, y, z), i|
          text += "  #{i+1}: (#{x}, #{y}, #{z})\n"
        end
      end
      
      text
    end


    def close
      @dialog.close
    end


    def delete
      Plugin.dialog_manager.remove(self)
    end


    def inspect
      return(self)
    end

  end

end
